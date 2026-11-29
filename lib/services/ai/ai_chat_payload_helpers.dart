import 'dart:convert';

import 'package:layatanahi_mobile/models/chat_source.dart';

/// Default upper limit for customer chatbot message characters.
const int aiMaxMessageLength = 4000;

/// Maximum number of recent turns included in stateless fallback `history`.
const int aiMaxHistoryEntries = 20;

/// Builds the JSON payload sent to `POST /api/v1/customer/chatbot/message`.
Map<String, dynamic> buildAiMessagePayload(
  String text, {
  String? sessionUuid,
  String? activeSessionUuid,
  List<Map<String, String>>? history,
  Map<String, dynamic>? confirmedMatch,
  String? audio,
  bool voiceEnabled = false,
  bool stream = false,
  ChatbotMode mode = ChatbotMode.agent,
}) {
  final clean = text.trim();
  final boundedMessage = clean.length > aiMaxMessageLength
      ? clean.substring(0, aiMaxMessageLength)
      : clean;

  final effectiveSessionUuid = (sessionUuid ?? activeSessionUuid)?.trim();

  final payload = <String, dynamic>{
    'mode': mode.name,
  };
  if (boundedMessage.isNotEmpty) {
    payload['message'] = boundedMessage;
  }
  if (effectiveSessionUuid != null && effectiveSessionUuid.isNotEmpty) {
    payload['session_uuid'] = effectiveSessionUuid;
  }
  if (history != null && history.isNotEmpty) {
    final capped = history.length > aiMaxHistoryEntries
        ? history.sublist(history.length - aiMaxHistoryEntries)
        : history;
    payload['history'] = capped
        .map(
          (e) => {
            'role': (e['role'] ?? 'user').toString(),
            'text': (e['text'] ?? '').toString(),
          },
        )
        .toList();
  }
  if (confirmedMatch != null && confirmedMatch.isNotEmpty) {
    payload['confirmed_match'] = confirmedMatch;
  }
  if (audio != null && audio.trim().isNotEmpty) {
    payload['audio'] = audio.trim();
  }
  if (voiceEnabled) {
    payload['voice_enabled'] = true;
  }
  if (stream) {
    payload['stream'] = true;
  }
  return payload;
}

/// Extracts a list payload from top-level or nested chatbot response envelopes.
List<dynamic>? extractAiListPayload(dynamic rawData, List<String> keys) {
  if (rawData is List) {
    return rawData;
  }
  if (rawData is! Map) {
    return null;
  }

  for (final key in keys) {
    final candidate = rawData[key];
    if (candidate is List) {
      return candidate;
    }
    if (candidate is Map) {
      for (final nestedKey in [...keys, 'data', 'items']) {
        final nested = candidate[nestedKey];
        if (nested is List) {
          return nested;
        }
      }
    }
  }

  final sessionObj = rawData['session'];
  if (sessionObj is Map) {
    for (final key in keys) {
      final candidate = sessionObj[key];
      if (candidate is List) {
        return candidate;
      }
    }
  }

  final dataObj = rawData['data'];
  if (dataObj is Map && dataObj['session'] is Map) {
    final nestedSession = dataObj['session'] as Map;
    for (final key in keys) {
      final candidate = nestedSession[key];
      if (candidate is List) {
        return candidate;
      }
    }
  }

  return null;
}

/// Extracts the most specific human-readable error message from a raw HTTP body.
String extractAiErrorMessage(String rawBody, {required String fallback}) {
  if (rawBody.trim().isEmpty) {
    return fallback;
  }
  try {
    final parsed = jsonDecode(rawBody);
    if (parsed is Map) {
      if (parsed['errors'] is Map) {
        final errors = parsed['errors'] as Map;
        for (final v in errors.values) {
          if (v is List && v.isNotEmpty && v.first != null) {
            final s = v.first.toString().trim();
            if (s.isNotEmpty) {
              return s;
            }
          } else if (v is String && v.trim().isNotEmpty) {
            return v.trim();
          }
        }
      }
      final msg = parsed['message']?.toString().trim();
      if (msg != null && msg.isNotEmpty) {
        return msg;
      }
    }
  } catch (_) {}
  return fallback;
}
