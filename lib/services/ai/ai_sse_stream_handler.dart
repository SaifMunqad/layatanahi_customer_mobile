import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:layatanahi_mobile/models/ai_models.dart';
import 'package:layatanahi_mobile/services/ai/ai_chat_payload_helpers.dart';
import 'package:layatanahi_mobile/services/ai/ai_sse_frame_dispatcher.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

export 'package:layatanahi_mobile/services/ai/ai_sse_frame_dispatcher.dart'
    show AiResponseHydrator;

/// Streams a customer AI chatbot query via SSE (`text/event-stream`), falling
/// back seamlessly when the server returns a synchronous JSON payload.
Stream<AiStreamEvent> streamAiChatMessage({
  required ApiService api,
  required String text,
  required String? Function() getActiveSessionUuid,
  required void Function(String uuid) onSessionUuid,
  required AiResponseHydrator hydrateResponse,
  String? sessionUuid,
  List<Map<String, String>>? history,
  Map<String, dynamic>? confirmedMatch,
  String? audio,
  bool voiceEnabled = false,
  ChatbotMode mode = ChatbotMode.agent,
}) {
  final controller = StreamController<AiStreamEvent>();
  StreamSubscription<String>? linesSub;
  Completer<void>? activeDoneCompleter;
  var cancelled = false;

  void cancelSub() {
    final sub = linesSub;
    linesSub = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
  }

  controller.onCancel = () {
    cancelled = true;
    cancelSub();
    final completer = activeDoneCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  };

  void emitError(String message, {int? statusCode, bool isUnauthorized = false, bool recoverable = false}) {
    if (!cancelled) {
      controller.add(
        AiStreamErrorEvent(
          message: message,
          statusCode: statusCode,
          isUnauthorized: isUnauthorized,
          canRecoverFromSession: recoverable &&
              ((sessionUuid ?? getActiveSessionUuid())?.trim().isNotEmpty ?? false),
        ),
      );
    }
  }

  () async {
    final clean = text.trim();
    final hasAudio = audio != null && audio.trim().isNotEmpty;
    if (clean.isEmpty && !hasAudio) {
      emitError('Message cannot be empty');
      await controller.close();
      return;
    }
    if (clean.length > aiMaxMessageLength) {
      emitError('Message exceeds the $aiMaxMessageLength character limit.');
      await controller.close();
      return;
    }

    final payload = buildAiMessagePayload(
      clean,
      sessionUuid: sessionUuid,
      activeSessionUuid: getActiveSessionUuid(),
      history: history,
      confirmedMatch: confirmedMatch,
      audio: audio,
      voiceEnabled: voiceEnabled,
      stream: true,
      mode: mode,
    );

    try {
      final streamed = await api.postStream(
        '/v1/customer/chatbot/message',
        body: payload,
        headers: const {'Accept': 'text/event-stream'},
        timeout: const Duration(seconds: 35),
      );
      if (cancelled) {
        await controller.close();
        return;
      }

      final statusCode = streamed.statusCode;
      if (statusCode < 200 || statusCode >= 300) {
        final rawBody = await streamed.stream.bytesToString();
        final errMsg = extractAiErrorMessage(
          rawBody,
          fallback: statusCode == 401
              ? 'Please sign in to use the AI Assistant.'
              : 'Server returned status $statusCode',
        );
        emitError(errMsg, statusCode: statusCode, isUnauthorized: statusCode == 401);
        await controller.close();
        return;
      }

      final contentType = (streamed.headers['content-type'] ?? '').toLowerCase();
      if (!contentType.contains('text/event-stream')) {
        await _handleJsonFallbackResponse(
          rawStream: streamed.stream,
          statusCode: statusCode,
          cancelled: () => cancelled,
          controller: controller,
          hydrateResponse: hydrateResponse,
        );
        return;
      }

      final linesStream = const Utf8Decoder(
        allowMalformed: true,
      ).bind(streamed.stream).transform(const LineSplitter());

      final doneCompleter = Completer<void>();
      activeDoneCompleter = doneCompleter;
      linesSub = _listenToSseLines(
        linesStream: linesStream,
        controller: controller,
        doneCompleter: doneCompleter,
        cancelled: () => cancelled,
        dispatcher: AiSseFrameDispatcher(
          onSessionUuid: onSessionUuid,
          hydrateResponse: hydrateResponse,
        ),
        emitRecoverableError: (msg) => emitError(msg, recoverable: true),
        cancelSubscription: cancelSub,
      );

      await doneCompleter.future;
      await controller.close();
    } on SocketException {
      emitError(
        'Failed to connect. Please check your internet connection and try again.',
        statusCode: 0,
        recoverable: true,
      );
      await controller.close();
    } on TimeoutException {
      emitError('Request timed out. Please try again.', statusCode: 408, recoverable: true);
      await controller.close();
    } catch (e) {
      emitError('Failed to communicate with AI Assistant: $e', recoverable: true);
      await controller.close();
    }
  }();

  return controller.stream;
}

Future<void> _handleJsonFallbackResponse({
  required dynamic rawStream,
  required int statusCode,
  required bool Function() cancelled,
  required StreamController<AiStreamEvent> controller,
  required AiResponseHydrator hydrateResponse,
}) async {
  final rawBody = await rawStream.bytesToString();
  dynamic decoded;
  try {
    decoded = rawBody.isNotEmpty ? jsonDecode(rawBody) : null;
  } catch (_) {
    decoded = null;
  }
  if (decoded is Map) {
    final map = Map<String, dynamic>.from(decoded);
    if (map['success'] == false) {
      if (!cancelled()) {
        controller.add(
          AiStreamErrorEvent(
            message:
                (map['message'] ?? 'Failed to communicate with AI Assistant')
                    .toString(),
            statusCode: statusCode,
          ),
        );
      }
      await controller.close();
      return;
    }
    final parsed = await hydrateResponse(map, statusCode: statusCode);
    if (!cancelled()) {
      controller.add(AiStreamDoneEvent(parsed));
    }
    await controller.close();
    return;
  }
  if (!cancelled()) {
    controller.add(
      const AiStreamErrorEvent(
        message: 'Unexpected response from AI Assistant.',
      ),
    );
  }
  await controller.close();
}

StreamSubscription<String> _listenToSseLines({
  required Stream<String> linesStream,
  required StreamController<AiStreamEvent> controller,
  required Completer<void> doneCompleter,
  required bool Function() cancelled,
  required AiSseFrameDispatcher dispatcher,
  required void Function(String message) emitRecoverableError,
  required void Function() cancelSubscription,
}) {
  var currentEvent = 'message';
  final dataLines = <String>[];
  var processing = Future<void>.value();

  void completeDone() {
    if (!doneCompleter.isCompleted) {
      doneCompleter.complete();
    }
  }

  return linesStream.listen(
    (line) {
      if (dispatcher.sawTerminal || cancelled()) {
        return;
      }
      processing = processing.then((_) async {
        if (dispatcher.sawTerminal || cancelled()) {
          return;
        }
        try {
          if (line.isEmpty) {
            if (dataLines.isNotEmpty) {
              final rawData = dataLines.join('\n');
              final evtName = currentEvent;
              currentEvent = 'message';
              dataLines.clear();

              final event = await dispatcher.dispatchFrame(evtName, rawData);
              if (event != null && !cancelled()) {
                controller.add(event);
                if (event is AiStreamDoneEvent || event is AiStreamErrorEvent) {
                  cancelSubscription();
                  completeDone();
                }
              }
            } else {
              currentEvent = 'message';
            }
            return;
          }

          if (line.startsWith(':')) {
            return;
          }
          if (line.startsWith('event:')) {
            currentEvent = line.substring(6).trim();
          } else if (line.startsWith('data:')) {
            final rawVal = line.substring(5);
            dataLines.add(rawVal.startsWith(' ') ? rawVal.substring(1) : rawVal);
          }
        } catch (e) {
          if (!dispatcher.sawTerminal && !cancelled()) {
            dispatcher.sawTerminal = true;
            emitRecoverableError('Failed to process AI Assistant response: $e');
          }
          cancelSubscription();
          completeDone();
        }
      });
    },
    onError: (Object err) {
      processing = processing.then((_) {
        if (!dispatcher.sawTerminal && !cancelled()) {
          dispatcher.sawTerminal = true;
          emitRecoverableError('Failed to communicate with AI Assistant: $err');
        }
        completeDone();
      });
    },
    onDone: () {
      processing = processing.then((_) async {
        try {
          if (!dispatcher.sawTerminal && !cancelled() && dataLines.isNotEmpty) {
            final event = await dispatcher.dispatchFrame(
              currentEvent,
              dataLines.join('\n'),
            );
            if (event != null && !cancelled()) {
              controller.add(event);
            }
          }
          if (!dispatcher.sawTerminal && !cancelled()) {
            emitRecoverableError(
              'Connection interrupted before response finished.',
            );
          }
        } catch (e) {
          if (!dispatcher.sawTerminal && !cancelled()) {
            dispatcher.sawTerminal = true;
            emitRecoverableError('Failed to communicate with AI Assistant: $e');
          }
        } finally {
          completeDone();
        }
      });
    },
    cancelOnError: true,
  );
}
