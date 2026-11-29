import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/ai_layout.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiChatService Tests', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
      AiChatService.instance.setThinkingExpandedForTesting(false);
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
      AiChatService.instance.setThinkingExpandedForTesting(false);
    });

    test('sendMessage parses AI response, suggestions, entities, and direct cards', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/chatbot/message'));
        final body = jsonDecode(request.body);
        expect(body['message'], equals('iPhone 15'));

        final responseBody = {
          'success': true,
          'message': 'Here is what I found for iPhone 15:',
          'suggestions': ['Compare with Galaxy S24', 'Check warranty'],
          'entities': [
            {'type': 'product', 'id': 1},
            {'type': 'brand', 'id': 1},
          ],
          'entity_ids': {
            'products': [1],
            'brands': [1],
            'categories': [],
            'branches': [],
          },
          'product_results': [
            {
              'id': 1,
              'name': 'iPhone 15 Pro Max',
              'brand': 'Apple',
              'price': 85000,
              'currency': 'AFN',
              'available': true,
              'branches': ['Kabul Main Branch'],
              'image_url': 'https://images.unsplash.com/iphone15.jpg',
            }
          ],
          'brand_results': [
            {
              'id': 1,
              'name': 'Apple',
              'logo_url': 'https://images.unsplash.com/apple.png',
            }
          ],
          'session_uuid': 'test-session-uuid-1234',
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      final response = await AiChatService.instance.sendMessage('iPhone 15');

      expect(response.success, isTrue);
      expect(response.message, contains('iPhone 15'));
      expect(response.suggestions.length, equals(2));
      expect(response.suggestions.first, equals('Compare with Galaxy S24'));
      expect(response.entities.length, equals(2));
      expect(response.entities.first.type, equals('product'));
      expect(response.entities.first.id, equals(1));
      expect(response.cards.products.length, equals(1));
      expect(response.cards.products.first.name, equals('iPhone 15 Pro Max'));
      expect(response.cards.products.first.price, equals(85000));
      expect(response.cards.brands.length, equals(1));
      expect(response.cards.brands.first.name, equals('Apple'));
      expect(response.sessionUuid, equals('test-session-uuid-1234'));
      expect(AiChatService.instance.activeSessionUuid, equals('test-session-uuid-1234'));
    });

    test('sendMessage triggers batch card hydration when only entities are returned', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/message')) {
          final responseBody = {
            'success': true,
            'message': 'Found 1 product for your query.',
            'suggestions': [],
            'entities': [
              {'type': 'product', 'id': 99},
            ],
            'entity_ids': {
              'products': [99],
              'brands': [],
              'categories': [],
              'branches': [],
            },
            'product_results': [], // Not hydrated initially
            'session_uuid': 'session-batch-test',
          };
          return http.Response(jsonEncode(responseBody), 200, headers: {
            'content-type': 'application/json',
          });
        } else if (request.url.path.endsWith('/cards/batch')) {
          final reqBody = jsonDecode(request.body);
          expect(reqBody['entities'], isNotNull);

          final batchResponseBody = {
            'success': true,
            'data': {
              'products': [
                {
                  'id': 99,
                  'name': 'Samsung Galaxy S24 Ultra',
                  'brand': 'Samsung',
                  'price': 75000,
                  'currency': 'AFN',
                  'available': true,
                  'branches': ['Kabul Tech Store'],
                  'image_url': 'https://images.unsplash.com/s24.jpg',
                }
              ],
              'brands': [],
              'categories': [],
              'branches': [],
            }
          };
          return http.Response(jsonEncode(batchResponseBody), 200, headers: {
            'content-type': 'application/json',
          });
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final response = await AiChatService.instance.sendMessage('Galaxy S24');

      expect(response.success, isTrue);
      expect(response.cards.products.length, equals(1));
      expect(response.cards.products.first.id, equals(99));
      expect(response.cards.products.first.name, equals('Samsung Galaxy S24 Ultra'));
    });

    test('batchHydrateCards resolves products, brands, categories, branches directly', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/cards/batch'));
        final responseBody = {
          'success': true,
          'data': {
            'products': [
              {
                'id': 10,
                'name': 'MacBook Air M3',
                'brand': 'Apple',
                'price': 110000,
                'currency': 'AFN',
                'available': true,
              }
            ],
            'brands': [
              {'id': 1, 'name': 'Apple', 'logo_url': 'apple.png'}
            ],
            'categories': [
              {'id': 5, 'name': 'Laptops', 'parent': 'Computers'}
            ],
            'branches': [
              {'id': 2, 'name': 'Shar-e-Naw Branch', 'address': 'Street 4, Kabul'}
            ],
          }
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      final cards = await AiChatService.instance.batchHydrateCards(
        entities: const [
          EntityReference(type: 'product', id: 10),
          EntityReference(type: 'brand', id: 1),
          EntityReference(type: 'category', id: 5),
          EntityReference(type: 'branch', id: 2),
        ],
      );

      expect(cards.products.length, equals(1));
      expect(cards.products.first.name, equals('MacBook Air M3'));
      expect(cards.brands.length, equals(1));
      expect(cards.categories.length, equals(1));
      expect(cards.branches.length, equals(1));
      expect(cards.branches.first.name, equals('Shar-e-Naw Branch'));
    });

    test('clearHistory resets sessionUuid and posts to server', () async {
      AiChatService.instance.setActiveSessionUuid('active-uuid');

      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/chatbot/mobile/clear-history'));
        return http.Response(jsonEncode({'success': true}), 200);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await AiChatService.instance.clearHistory();
      expect(result, isTrue);
      expect(AiChatService.instance.activeSessionUuid, isNull);
    });
  });

  group('AiLayout Widget Tests', () {
    setUp(() {
      AiChatService.instance.setThinkingExpandedForTesting(false);
    });

    tearDown(() {
      AiChatService.instance.setThinkingExpandedForTesting(false);
    });

    testWidgets('Renders header, initial greeting, and initial suggested prompts', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AiLayout(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Layatanahi AI'), findsAtLeastNWidgets(1));
      expect(find.text('Online Assistant'), findsOneWidget);
      expect(find.textContaining('Hello! I am your Layatanahi AI assistant'), findsOneWidget);
      expect(find.text('🔥 Trending Tech Deals'), findsOneWidget);
    });

    testWidgets('Sending query calls AI service and renders response and product card', (tester) async {
      final mockClient = MockClient((request) async {
        final responseBody = {
          'success': true,
          'message': 'Here is the Sony WH-1000XM5 headphones:',
          'suggestions': ['Check colors', 'Warranty terms'],
          'entities': [
            {'type': 'product', 'id': 55},
          ],
          'entity_ids': {
            'products': [55],
            'brands': [],
            'categories': [],
            'branches': [],
          },
          'product_results': [
            {
              'id': 55,
              'name': 'Sony WH-1000XM5',
              'brand': 'Sony',
              'price': 24500,
              'currency': 'AFN',
              'available': true,
              'branches': ['Sony Official Store'],
              'image_url': 'https://images.unsplash.com/sony.jpg',
            }
          ],
          'session_uuid': 'session-sony-123',
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: AiLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // Enter query in chat input
      final textFieldFinder = find.byType(TextField);
      await tester.enterText(textFieldFinder, 'Sony headphones');
      await tester.testTextInput.receiveAction(TextInputAction.send);

      // Verify user message echoed immediately
      await tester.pump();
      expect(find.text('Sony headphones'), findsOneWidget);

      // Pump to process AI response and scroll to bottom
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      // Verify product card rendered at bottom
      expect(find.text('RECOMMENDED PRODUCTS'), findsOneWidget);
      expect(find.text('Sony WH-1000XM5'), findsOneWidget);
      expect(find.text('24,500 AFN'), findsOneWidget);

      // Dynamic suggestions updated
      expect(find.text('Check colors'), findsOneWidget);
      expect(find.text('Warranty terms'), findsOneWidget);

      // Scroll up to verify AI text and user prompt above the tall product card
      await tester.drag(find.byType(ListView).first, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.text('Sony headphones'), findsOneWidget);
      expect(find.text('Here is the Sony WH-1000XM5 headphones:'), findsOneWidget);
    });

    testWidgets('Renders incoming markdown tables, links, and code blocks using MarkdownBody', (tester) async {
      const markdownMsg = '''
### Comparison Overview

Here is a comparison table:

| Product | Price | Warranty |
| :--- | :--- | :--- |
| Galaxy S24 Ultra | 75,000 AFN | 1 Year |
| iPhone 15 Pro | 85,000 AFN | 1 Year |

Visit our official website: [Official Store](https://layatanahi.af)
''';

      final mockClient = MockClient((request) async {
        final responseBody = {
          'success': true,
          'message': markdownMsg,
          'suggestions': [],
          'entities': [],
          'entity_ids': {
            'products': [],
            'brands': [],
            'categories': [],
            'branches': [],
          },
          'product_results': [],
          'session_uuid': 'session-md-123',
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: AiLayout(),
        ),
      );
      await tester.pumpAndSettle();

      final textFieldFinder = find.byType(TextField);
      await tester.enterText(textFieldFinder, 'Compare phones table');
      await tester.testTextInput.receiveAction(TextInputAction.send);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      // Verify MarkdownBody is rendered without cramped Table widgets
      expect(find.byType(MarkdownBody), findsAtLeastNWidgets(1));
      expect(find.byType(Table), findsNothing);
      expect(find.textContaining('Galaxy S24 Ultra'), findsOneWidget);
      expect(find.textContaining('85,000 AFN'), findsOneWidget);
      expect(find.text('Comparison Overview'), findsOneWidget);
      expect(find.textContaining('Official Store'), findsOneWidget);
    });

    testWidgets('Renders hydrated CategoryCard and BusinessBranchCard in AI chat', (tester) async {
      final mockClient = MockClient((request) async {
        final responseBody = {
          'success': true,
          'message': 'Here are the recommended categories and nearby store branches:',
          'suggestions': [],
          'entities': [],
          'entity_ids': {
            'products': [],
            'brands': [],
            'categories': [1],
            'branches': [1],
          },
          'product_results': [],
          'category_results': [
            {
              'id': 1,
              'name': 'Smartphones',
              'image_url': 'https://images.unsplash.com/smartphones.jpg',
            }
          ],
          'branch_results': [
            {
              'id': 1,
              'name': 'Shar-e-Naw Tech Branch',
              'business_name': 'Kabul Tech Hub',
              'address': 'Street 4, Shar-e-Naw, Kabul',
              'phone': '+93 700 123 456',
            }
          ],
          'session_uuid': 'session-cards-123',
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: AiLayout(),
        ),
      );
      await tester.pumpAndSettle();

      final textFieldFinder = find.byType(TextField);
      await tester.enterText(textFieldFinder, 'Where can I buy phones?');
      await tester.testTextInput.receiveAction(TextInputAction.send);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      // Verify category card is rendered with CategoryCard component
      expect(find.text('CATEGORIES'), findsOneWidget);
      expect(find.byType(CategoryCard), findsOneWidget);
      expect(find.text('Smartphones'), findsOneWidget);

      // Verify branch card is rendered with BusinessBranchCard component
      expect(find.text('BUSINESS BRANCHES'), findsOneWidget);
      expect(find.byType(BusinessBranchCard), findsOneWidget);
      expect(find.text('Shar-e-Naw Tech Branch'), findsOneWidget);
      expect(find.text('Kabul Tech Hub'), findsOneWidget);
      expect(find.text('Street 4, Shar-e-Naw, Kabul'), findsOneWidget);
      expect(find.text('+93 700 123 456'), findsOneWidget);
    });
  });

  group('AiChatService SSE Streaming, Sessions & Transcribe Tests', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
    });

    test('streamMessage parses comments, status, thought, split UTF-8 chunks, and done event', () async {
      final ssePayload = [
        ': stream-start\n\n',
        'event: status\ndata: {"status":"thinking"}\n\n',
        'event: status\ndata: {"status":"searching_products"}\n\n',
        'event: thought\ndata: {"thought":"Checking catalog..."}\n\n',
        'event: chunk\ndata: {"chunk":"سلام! ","is_final":false,"message_id":"m-1"}\n\n',
        'event: chunk\ndata: {"chunk":"Here are phones.","is_final":true,"message_id":"m-1"}\n\n',
        'event: done\ndata: ${jsonEncode({
          'message': 'سلام! Here are phones.',
          'session_uuid': 'sse-session-001',
          'message_id': 'm-1',
          'provider': 'gemini',
          'suggestions': ['Compare prices'],
          'entities': [
            {'type': 'product', 'id': 77},
          ],
          'entity_ids': {
            'products': [77],
            'brands': [],
            'categories': [],
            'branches': [],
          },
          'product_results': [
            {
              'id': 77,
              'name': 'Pixel 9 Pro',
              'brand': 'Google',
              'price': 68000,
              'currency': 'AFN',
              'available': true,
            }
          ],
        })}\n\n',
        // Anything after done must be ignored
        'event: chunk\ndata: {"chunk":"TRAILING","is_final":false}\n\n',
      ].join();

      final bytes = utf8.encode(ssePayload);
      // Split deliberately across a multi-byte Dari UTF-8 sequence to test decoder safety
      final controller = StreamController<List<int>>();

      final mockClient = MockClient.streaming((request, bodyStream) async {
        expect(request.url.path, equals('/api/v1/customer/chatbot/message'));
        expect(request.headers['Accept'], equals('text/event-stream'));
        final bodyBytes = await bodyStream.toBytes();
        final reqJson = jsonDecode(utf8.decode(bodyBytes)) as Map<String, dynamic>;
        expect(reqJson['stream'], isTrue);
        expect(reqJson['message'], equals('Show phones'));

        scheduleMicrotask(() {
          const splitPoint = 202; // cuts near UTF-8 bytes
          controller.add(bytes.sublist(0, splitPoint));
          controller.add(bytes.sublist(splitPoint));
          controller.close();
        });

        return http.StreamedResponse(
          controller.stream,
          200,
          headers: {'content-type': 'text/event-stream; charset=utf-8'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      final events = await AiChatService.instance.streamMessage('Show phones').toList();

      expect(events.whereType<AiStreamStatusEvent>().map((e) => e.status),
          equals(['thinking', 'searching_products']));
      expect(events.whereType<AiStreamThoughtEvent>().single.thought,
          equals('Checking catalog...'));
      final chunks = events.whereType<AiStreamChunkEvent>().toList();
      expect(chunks.length, equals(2));
      expect(chunks.map((c) => c.chunk).join(), equals('سلام! Here are phones.'));

      final done = events.whereType<AiStreamDoneEvent>().single;
      expect(done.response.message, equals('سلام! Here are phones.'));
      expect(done.response.sessionUuid, equals('sse-session-001'));
      expect(done.response.messageId, equals('m-1'));
      expect(done.response.provider, equals('gemini'));
      expect(done.response.cards.products.single.name, equals('Pixel 9 Pro'));
      expect(AiChatService.instance.activeSessionUuid, equals('sse-session-001'));
    });

    test('streamMessage uses in-memory card cache on subsequent turns to skip duplicate /cards/batch', () async {
      int batchCalls = 0;

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/message')) {
          return http.Response(
            'event: done\ndata: ${jsonEncode({
              'message': 'Product #500 info',
              'session_uuid': 'cache-sess-1',
              'entities': [
                {'type': 'product', 'id': 500},
              ],
              'entity_ids': {
                'products': [500],
                'brands': [],
                'categories': [],
                'branches': [],
              },
            })}\n\n',
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }
        if (request.url.path.endsWith('/cards/batch')) {
          batchCalls++;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'products': [
                  {
                    'id': 500,
                    'name': 'Cached Laptop X1',
                    'brand': 'Lenovo',
                    'price': 92000,
                    'currency': 'AFN',
                    'available': true,
                  }
                ],
                'brands': [],
                'categories': [],
                'branches': [],
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final firstEvents = await AiChatService.instance.streamMessage('First query').toList();
      final secondEvents = await AiChatService.instance.streamMessage('Follow-up query').toList();

      expect(batchCalls, equals(1));
      final firstDone = firstEvents.whereType<AiStreamDoneEvent>().single;
      final secondDone = secondEvents.whereType<AiStreamDoneEvent>().single;
      expect(firstDone.response.cards.products.single.name, equals('Cached Laptop X1'));
      expect(secondDone.response.cards.products.single.name, equals('Cached Laptop X1'));
    });

    test('streamMessage handles error event, blocked done event, and 401 unauthorized', () async {
      // 1. SSE error event
      ApiService.instance.setClientForTesting(
        MockClient((request) async => http.Response(
              'event: error\ndata: {"message":"Rate limit reached"}\n\n',
              200,
              headers: {'content-type': 'text/event-stream'},
            )),
      );
      final errEvents = await AiChatService.instance.streamMessage('Hi').toList();
      expect(errEvents.single, isA<AiStreamErrorEvent>());
      expect((errEvents.single as AiStreamErrorEvent).message, equals('Rate limit reached'));

      // 2. Blocked done event
      ApiService.instance.setClientForTesting(
        MockClient((request) async => http.Response(
              'event: done\ndata: ${jsonEncode({
                'message': 'I can only help with Layatanahi shopping questions.',
                'blocked': true,
                'session_uuid': 'blk-1',
              })}\n\n',
              200,
              headers: {'content-type': 'text/event-stream'},
            )),
      );
      final blkEvents = await AiChatService.instance.streamMessage('Write poem').toList();
      final blkDone = blkEvents.single as AiStreamDoneEvent;
      expect(blkDone.response.blocked, isTrue);

      // 3. HTTP 401
      ApiService.instance.setClientForTesting(
        MockClient((request) async => http.Response(
              jsonEncode({'message': 'Unauthenticated.'}),
              401,
              headers: {'content-type': 'application/json'},
            )),
      );
      final authEvents = await AiChatService.instance.streamMessage('Phones').toList();
      final authErr = authEvents.single as AiStreamErrorEvent;
      expect(authErr.isUnauthorized, isTrue);
      expect(authErr.statusCode, equals(401));
    });

    test('streamMessage validates 4000-char limit and caps history at 20 entries', () async {
      final tooLong = 'a' * 4001;
      final overLimitEvents = await AiChatService.instance.streamMessage(tooLong).toList();
      expect(overLimitEvents.single, isA<AiStreamErrorEvent>());

      final history = List.generate(
        25,
        (i) => {'role': i.isEven ? 'user' : 'assistant', 'text': 'turn $i'},
      );
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final sentHistory = body['history'] as List;
          expect(sentHistory.length, equals(20));
          expect(sentHistory.first['text'], equals('turn 5'));
          expect(body['confirmed_match'], equals({'type': 'brand', 'id': 3}));
          expect(body['voice_enabled'], isTrue);
          return http.Response(
            jsonEncode({'success': true, 'message': 'OK', 'session_uuid': 's-hist'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final res = await AiChatService.instance.sendMessage(
        'Check',
        history: history,
        confirmedMatch: {'type': 'brand', 'id': 3},
        voiceEnabled: true,
      );
      expect(res.success, isTrue);
    });

    test('session CRUD (listSessions, createSession, loadSessionMessages with batch hydration, deleteSession)', () async {
      int batchHydrationCount = 0;

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          final path = request.url.path;
          if (path == '/api/v1/customer/chatbot/mobile/sessions' && request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'sessions': [
                  {
                    'uuid': 'sess-a',
                    'title': 'Gaming Laptops',
                    'updated_at': DateTime.now().toIso8601String(),
                    'messages_count': 4,
                  },
                ],
              }),
              200,
            );
          }
          if (path == '/api/v1/customer/chatbot/mobile/sessions' && request.method == 'POST') {
            final req = jsonDecode(request.body) as Map<String, dynamic>;
            expect(req['title'], equals('New Phones'));
            return http.Response(
              jsonEncode({
                'success': true,
                'session': {'uuid': 'sess-created', 'title': 'New Phones'},
              }),
              201,
            );
          }
          if (path == '/api/v1/customer/chatbot/mobile/sessions/sess-a' && request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'messages': [
                  {'id': '1', 'role': 'user', 'text': 'Best ASUS laptop?'},
                  {
                    'id': '2',
                    'role': 'assistant',
                    'text': 'Check out ROG Zephyrus:',
                    'entities': [
                      {'type': 'product', 'id': 301},
                    ],
                    'entity_ids': {
                      'products': [301],
                      'brands': [],
                      'categories': [],
                      'branches': [],
                    },
                    'suggestions': ['Compare RAM options'],
                  },
                ],
              }),
              200,
            );
          }
          if (path == '/api/v1/customer/cards/batch') {
            batchHydrationCount++;
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'products': [
                    {
                      'id': 301,
                      'name': 'ASUS ROG Zephyrus',
                      'brand': 'ASUS',
                      'price': 145000,
                      'currency': 'AFN',
                      'available': true,
                    },
                  ],
                  'brands': [],
                  'categories': [],
                  'branches': [],
                },
              }),
              200,
            );
          }
          if (path == '/api/v1/customer/chatbot/mobile/sessions/sess-a' && request.method == 'DELETE') {
            return http.Response(jsonEncode({'success': true}), 200);
          }
          return http.Response('{}', 404);
        }),
      );

      final listRes = await AiChatService.instance.listSessions();
      expect(listRes.success, isTrue);
      expect(listRes.sessions.single.uuid, equals('sess-a'));
      expect(listRes.sessions.single.title, equals('Gaming Laptops'));

      final created = await AiChatService.instance.createSession(title: 'New Phones');
      expect(created?.uuid, equals('sess-created'));
      expect(AiChatService.instance.activeSessionUuid, equals('sess-created'));

      final loaded = await AiChatService.instance.loadSessionMessages('sess-a');
      expect(loaded.success, isTrue);
      expect(loaded.messages.length, equals(2));
      expect(loaded.messages.first.isUser, isTrue);
      expect(loaded.messages.last.cards.products.single.name, equals('ASUS ROG Zephyrus'));
      expect(batchHydrationCount, equals(1));
      expect(AiChatService.instance.activeSessionUuid, equals('sess-a'));

      final deleted = await AiChatService.instance.deleteSession('sess-a');
      expect(deleted, isTrue);
      expect(AiChatService.instance.activeSessionUuid, isNull);
    });

    test('transcribeAudio posts audio and optional mime_type to /mobile/transcribe', () async {
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          expect(request.url.path, equals('/api/v1/customer/chatbot/mobile/transcribe'));
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['audio'], equals('base64-audio-data'));
          expect(body['mime_type'], equals('audio/ogg'));
          return http.Response(
            jsonEncode({'success': true, 'text': 'Show me Samsung phones'}),
            200,
          );
        }),
      );

      final res = await AiChatService.instance.transcribeAudio(
        'base64-audio-data',
        mimeType: 'audio/ogg',
      );
      expect(res.success, isTrue);
      expect(res.text, equals('Show me Samsung phones'));
    });
  });

  group('AiLayout Streaming, Retry & History UI Tests', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
    });

    testWidgets('Streams SSE chunks live and replaces with final done message', (tester) async {
      final controller = StreamController<List<int>>();

      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          scheduleMicrotask(() async {
            controller.add(utf8.encode('event: status\ndata: {"status":"searching_products"}\n\n'));
            await Future<void>.delayed(const Duration(milliseconds: 20));
            controller.add(utf8.encode('event: chunk\ndata: {"chunk":"Found ","is_final":false}\n\n'));
            await Future<void>.delayed(const Duration(milliseconds: 20));
            controller.add(utf8.encode(
              'event: done\ndata: ${jsonEncode({
                'message': 'Found MacBook Pro 14!',
                'session_uuid': 'ui-sse-1',
                'suggestions': ['Show warranty'],
              })}\n\n',
            ));
            await controller.close();
          });
          return http.StreamedResponse(
            controller.stream,
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'MacBook');
      await tester.testTextInput.receiveAction(TextInputAction.send);

      // Pump past first status & chunk
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();

      expect(find.text('Found MacBook Pro 14!'), findsOneWidget);
      expect(find.text('Show warranty'), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    });

    testWidgets('Shows Retry button on error and recovers on tap', (tester) async {
      int attempts = 0;
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          attempts++;
          if (attempts == 1) {
            return http.Response(
              'event: error\ndata: {"message":"Temporary server error"}\n\n',
              200,
              headers: {'content-type': 'text/event-stream'},
            );
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Recovered answer!',
              'session_uuid': 'retry-sess',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Check price');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(find.text('Temporary server error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Temporary server error'), findsNothing);
      expect(attempts, equals(2));
      expect(find.text('Recovered answer!'), findsOneWidget);
    });

    testWidgets('Stop streaming button cancels in-flight SSE stream cleanly', (tester) async {
      bool streamCancelled = false;
      final controller = StreamController<List<int>>(
        onCancel: () {
          streamCancelled = true;
        },
      );

      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          scheduleMicrotask(() {
            controller.add(utf8.encode('event: chunk\ndata: {"chunk":"Partial answer","is_final":false}\n\n'));
          });
          return http.StreamedResponse(
            controller.stream,
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Stop test');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(find.text('Partial answer'), findsOneWidget);
      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pumpAndSettle();

      expect(streamCancelled, isTrue);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
      expect(find.text('Partial answer'), findsOneWidget);
    });

    testWidgets('Dropped SSE stream recovers persisted turns from GET /sessions/{uuid}', (tester) async {
      AiChatService.instance.setActiveSessionUuid('drop-sess');

      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          if (request.url.path == '/api/v1/customer/chatbot/message') {
            final controller = StreamController<List<int>>();
            scheduleMicrotask(() async {
              controller.add(utf8.encode('event: status\ndata: {"status":"thinking"}\n\n'));
              await controller.close(); // Dropped before done/error
            });
            return http.StreamedResponse(
              controller.stream,
              200,
              headers: {'content-type': 'text/event-stream'},
            );
          }
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/drop-sess') {
            final body = utf8.encode(jsonEncode({
              'success': true,
              'messages': [
                {'role': 'user', 'text': 'Check stock'},
                {'role': 'assistant', 'text': 'Recovered from session history!'},
              ],
            }));
            return http.StreamedResponse(Stream.value(body), 200);
          }
          return http.StreamedResponse(const Stream.empty(), 404);
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Check stock');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(find.text('Recovered from session history!'), findsOneWidget);
    });

    testWidgets('History sheet lists sessions and loads selected session messages', (tester) async {
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions' &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'sessions': [
                  {
                    'uuid': 'hist-1',
                    'title': 'Tablet Comparison',
                    'last_message': 'iPad Air vs Tab S9',
                    'updated_at': DateTime.now().toIso8601String(),
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/hist-1' &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'messages': [
                  {'role': 'user', 'text': 'Compare iPad Air and Tab S9'},
                  {'role': 'assistant', 'text': 'Here is how they compare:'},
                ],
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.history_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Tablet Comparison'), findsOneWidget);
      await tester.tap(find.text('Tablet Comparison'));
      await tester.pumpAndSettle();

      expect(find.text('Compare iPad Air and Tab S9'), findsOneWidget);
      expect(find.text('Here is how they compare:'), findsOneWidget);
      expect(AiChatService.instance.activeSessionUuid, equals('hist-1'));
    });

    testWidgets('History sheet loads nested session.messages and paginated sessions', (tester) async {
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions' &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'sessions': {
                  'data': [
                    {
                      'session_uuid': 'hist-nested-1',
                      'title': '',
                      'last_message': {'text': 'Find Samsung phones'},
                      'messages_count': 2,
                      'updated_at': DateTime.now().toIso8601String(),
                    },
                  ],
                },
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/hist-nested-1' &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'session': {
                  'uuid': 'hist-nested-1',
                  'messages': [
                    {'sender': 'customer', 'content': 'Find Samsung phones'},
                    {
                      'sender': 'bot',
                      'content': 'Here are Samsung options:',
                      'metadata': jsonEncode({
                        'product_results': [
                          {
                            'id': 777,
                            'name': 'Galaxy S24',
                            'brand': 'Samsung',
                            'price': 65000,
                            'currency': 'AFN',
                            'available': true,
                          },
                        ],
                      }),
                    },
                  ],
                },
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.history_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Find Samsung phones'), findsOneWidget);
      await tester.tap(find.text('Find Samsung phones'));
      await tester.pumpAndSettle();

      expect(find.text('RECOMMENDED PRODUCTS'), findsOneWidget);
      expect(find.text('Galaxy S24'), findsOneWidget);
      expect(AiChatService.instance.activeSessionUuid, equals('hist-nested-1'));

      // Scroll up to verify the persisted user turn above the tall product card
      await tester.drag(find.byType(ListView).first, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('Find Samsung phones'), findsOneWidget);
      expect(find.text('Here are Samsung options:'), findsOneWidget);
    });

    testWidgets('Does not render items in a table when product cards are returned', (tester) async {
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'session_uuid': 'no-table-sess',
              'message': 'Here are the available phones:\n\n'
                  '| Product | Brand | Price |\n'
                  '| --- | --- | --- |\n'
                  '| Pixel 9 Pro | Google | 88000 AFN |\n\n'
                  'Tap a card below for details.',
              'product_results': [
                {
                  'id': 888,
                  'name': 'Pixel 9 Pro',
                  'brand': 'Google',
                  'price': 88000,
                  'currency': 'AFN',
                  'available': true,
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Show Pixel phones');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(find.text('Here are the available phones:'), findsOneWidget);
      expect(find.text('Tap a card below for details.'), findsOneWidget);
      // Table headers/widget must NOT be rendered
      expect(find.byType(Table), findsNothing);
      expect(find.text('88000 AFN'), findsNothing);
      // Product card IS rendered
      expect(find.text('RECOMMENDED PRODUCTS'), findsOneWidget);
      expect(find.text('Pixel 9 Pro'), findsOneWidget);
    });

    test('formatAssistantMarkdownForDisplay strips tables with cards and formats non-card tables as bullets', () {
      const withTable = 'Intro text:\n\n| Item | Price |\n| --- | --- |\n| Phone A | 500 |\n\nOutro text.';

      expect(
        formatAssistantMarkdownForDisplay(withTable, hasCards: true, isStreaming: false),
        equals('Intro text:\n\nOutro text.'),
      );
      expect(
        formatAssistantMarkdownForDisplay(withTable, hasCards: false, isStreaming: true),
        equals('Intro text:\n\nOutro text.'),
      );
      expect(
        formatAssistantMarkdownForDisplay(withTable, hasCards: false, isStreaming: false),
        equals('Intro text:\n\n- **Phone A** · Price: 500\n\nOutro text.'),
      );
    });

    test('loadSessionMessages unwraps metadata.results even when top-level results are empty', () async {
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/res-meta-1') {
            return http.Response(
              jsonEncode({
                'success': true,
                'messages': [
                  {'role': 'user', 'text': 'Show MacBooks'},
                  {
                    'role': 'bot',
                    'text': 'Here are available MacBooks:',
                    'product_results': [],
                    'metadata': {
                      'results': {
                        'product_results': [
                          {
                            'id': 901,
                            'name': 'MacBook Pro 16',
                            'brand': 'Apple',
                            'price': 195000,
                            'currency': 'AFN',
                            'available': true,
                          },
                        ],
                      },
                    },
                  },
                ],
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      );

      final res = await AiChatService.instance.loadSessionMessages('res-meta-1');
      expect(res.success, isTrue);
      expect(res.messages.length, equals(2));
      expect(res.messages.last.cards.products.single.name, equals('MacBook Pro 16'));
    });

    testWidgets('Resets chat messages cleanly when active account changes or signs out', (tester) async {
      AppController.instance.debugSetLoggedIn(true);
      addTearDown(() => AppController.instance.debugSetLoggedIn(false));

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'session_uuid': 'acct-sess-1',
              'message': 'Private reply for user 1',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'My private query');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(find.text('My private query'), findsOneWidget);
      expect(find.text('Private reply for user 1'), findsOneWidget);

      AppController.instance.debugSetLoggedIn(false);
      await tester.pumpAndSettle();

      expect(find.text('My private query'), findsNothing);
      expect(find.text('Private reply for user 1'), findsNothing);
      expect(find.textContaining('Hello! I am your Layatanahi AI assistant'), findsOneWidget);
    });
  });

  group('Ask / Agent Mode & Citation Sources Tests', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
      AiChatService.instance.setModeForTesting(ChatbotMode.agent);
      ExternalLauncherService.resetTestOverrides();
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      AiChatService.instance.setActiveSessionUuid(null);
      AiChatService.instance.clearCardCache();
      AiChatService.instance.setModeForTesting(ChatbotMode.agent);
      ExternalLauncherService.resetTestOverrides();
    });

    test('ChatbotModeX.fromValue uses ask for "ask" and defaults all others to agent', () {
      expect(ChatbotModeX.fromValue('ask'), equals(ChatbotMode.ask));
      expect(ChatbotModeX.fromValue('ASK'), equals(ChatbotMode.ask));
      expect(ChatbotModeX.fromValue('agent'), equals(ChatbotMode.agent));
      expect(ChatbotModeX.fromValue(null), equals(ChatbotMode.agent));
      expect(ChatbotModeX.fromValue(''), equals(ChatbotMode.agent));
      expect(ChatbotModeX.fromValue('live_voice'), equals(ChatbotMode.agent));
    });

    test('createSession sends mode and loadSessionMessages parses session mode and message sources', () async {
      Map<String, dynamic>? createBody;
      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions' &&
              request.method == 'POST') {
            createBody = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'success': true,
                'session': {
                  'uuid': 'ask-sess-1',
                  'title': 'Docs Inquiry',
                  'metadata': {'mode': 'ask'},
                },
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/ask-sess-1' &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'mode': 'ask',
                'messages': [
                  {'role': 'user', 'text': 'How do invoices work?'},
                  {
                    'role': 'assistant',
                    'text': 'Check Purchase Invoices guide.',
                    'metadata': {
                      'mode': 'ask',
                      'sources': [
                        {
                          'type': 'docs',
                          'title': 'Purchase Invoices',
                          'url': '',
                          'path': '/docs/business/purchase-invoices',
                        },
                        {
                          'type': 'web',
                          'title': 'Accounting Guide',
                          'url': 'https://example.com/accounting',
                        },
                      ],
                    },
                  },
                ],
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      );

      final created = await AiChatService.instance.createSession(
        title: 'Docs Inquiry',
        mode: ChatbotMode.ask,
      );
      expect(createBody?['mode'], equals('ask'));
      expect(created?.uuid, equals('ask-sess-1'));
      expect(created?.mode, equals(ChatbotMode.ask));

      final loaded =
          await AiChatService.instance.loadSessionMessages('ask-sess-1');
      expect(loaded.success, isTrue);
      expect(loaded.mode, equals(ChatbotMode.ask));
      expect(loaded.messages.last.sources.length, equals(2));
      expect(loaded.messages.last.sources.first.isDocs, isTrue);
      expect(
        loaded.messages.last.sources.first.resolveUrl(ApiConfig.serverOrigin),
        equals('${ApiConfig.serverOrigin}/docs/business/purchase-invoices'),
      );
    });

    test('streamMessage sends selected mode and parses sources from final chunk and done events', () async {
      Map<String, dynamic>? sentBody;
      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          final bodyBytes = await bodyStream.toBytes();
          sentBody = jsonDecode(utf8.decode(bodyBytes)) as Map<String, dynamic>;
          final ssePayload = [
            'event: chunk\n',
            'data: ${jsonEncode({'chunk': 'Read-only answer.', 'is_final': true, 'data': {'mode': 'ask', 'sources': [{'type': 'docs', 'title': 'FAQ', 'url': 'https://layatanahi.store/docs/faq'}]}})}\n\n',
            'event: done\n',
            'data: ${jsonEncode({'message': 'Read-only answer.', 'mode': 'ask', 'sources': [{'type': 'docs', 'title': 'FAQ', 'url': 'https://layatanahi.store/docs/faq'}]})}\n\n',
          ].join();
          return http.StreamedResponse(
            Stream.value(utf8.encode(ssePayload)),
            200,
            headers: {'content-type': 'text/event-stream; charset=utf-8'},
          );
        }),
      );

      final events = await AiChatService.instance
          .streamMessage('Where is FAQ?', mode: ChatbotMode.ask)
          .toList();

      expect(sentBody?['mode'], equals('ask'));
      final chunkEvent = events.whereType<AiStreamChunkEvent>().single;
      expect(chunkEvent.mode, equals(ChatbotMode.ask));
      expect(chunkEvent.sources.single.title, equals('FAQ'));
      final doneEvent = events.whereType<AiStreamDoneEvent>().single;
      expect(doneEvent.response.mode, equals(ChatbotMode.ask));
      expect(doneEvent.response.sources.single.url, equals('https://layatanahi.store/docs/faq'));
    });

    testWidgets('Ask label fills cyan on click, switches placeholder, sends ask mode, and renders/opens source chips', (tester) async {
      final capturedModes = <String?>[];
      final launchedUrls = <(Uri, LaunchMode)>[];
      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launchedUrls.add((uri, mode));
        return true;
      };

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path == '/api/v1/customer/chatbot/message') {
            final reqJson = jsonDecode(request.body) as Map<String, dynamic>;
            capturedModes.add(reqJson['mode']?.toString());
            return http.Response(
              jsonEncode({
                'success': true,
                'session_uuid': 'ask-ui-1',
                'mode': 'ask',
                'message': 'You can track orders from your account.',
                'product_results': [],
                'suggestions': [],
                'sources': [
                  {
                    'type': 'docs',
                    'title': 'Order Guide',
                    'url': '',
                    'path': '/docs/customer/orders',
                  },
                  {
                    'type': 'web',
                    'title': 'Help Center',
                    'url': 'https://example.com/help',
                  },
                ],
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      final askFinder = find.byKey(const ValueKey('ai_ask_mode_button'));
      expect(askFinder, findsOneWidget);
      expect(
        tester.widget<Material>(askFinder).color,
        equals(Colors.transparent),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration?.hintText,
        equals('Ask Layatanahi AI anything...'),
      );

      // Tap Ask label -> fills neutral active charcoal in light theme & switches placeholder
      await tester.tap(askFinder);
      await tester.pumpAndSettle();

      expect(
        tester.widget<Material>(askFinder).color,
        equals(const Color(0xFF18181B)),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration?.hintText,
        equals('Ask from docs or web (read-only)...'),
      );

      // Send prompt in Ask mode
      await tester.enterText(find.byType(TextField), 'How do I track orders?');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(capturedModes, equals(['ask']));
      expect(find.text('Sources'), findsOneWidget);
      expect(find.text('Order Guide'), findsOneWidget);
      expect(find.text('Help Center'), findsOneWidget);

      await tester.tap(find.text('Order Guide'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Help Center'));
      await tester.pumpAndSettle();

      expect(launchedUrls.length, equals(2));
      expect(
        launchedUrls[0].$1.toString(),
        equals('${ApiConfig.serverOrigin}/docs/customer/orders'),
      );
      expect(launchedUrls[0].$2, equals(LaunchMode.inAppBrowserView));
      expect(launchedUrls[1].$1.toString(), equals('https://example.com/help'));
      expect(launchedUrls[1].$2, equals(LaunchMode.externalApplication));
    });

    testWidgets('Loading session syncs Ask mode toggle and disables toggle while streaming', (tester) async {
      final streamRelease = Completer<void>();
      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions' &&
              request.method == 'GET') {
            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  jsonEncode({
                    'success': true,
                    'sessions': [
                      {'uuid': 'sess-ask', 'title': 'Ask Session', 'metadata': {'mode': 'ask'}},
                      {'uuid': 'sess-other', 'title': 'Default Session'},
                    ],
                  }),
                ),
              ),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/sess-ask') {
            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  jsonEncode({
                    'success': true,
                    'mode': 'ask',
                    'messages': [
                      {'role': 'user', 'text': 'Docs question'},
                      {'role': 'assistant', 'text': 'Docs answer'},
                    ],
                  }),
                ),
              ),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/v1/customer/chatbot/mobile/sessions/sess-other') {
            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  jsonEncode({
                    'success': true,
                    'mode': 'custom_agent',
                    'messages': [
                      {'role': 'user', 'text': 'Agent question'},
                      {'role': 'assistant', 'text': 'Agent answer'},
                    ],
                  }),
                ),
              ),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          await streamRelease.future;
          return http.StreamedResponse(
            Stream.value(
              utf8.encode(
                'event: done\ndata: ${jsonEncode({'message': 'Done'})}\n\n',
              ),
            ),
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: AiLayout()));
      await tester.pumpAndSettle();

      // Open history and load Ask session -> Ask button becomes filled cyan
      await tester.tap(find.byIcon(Icons.history_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ask Session'));
      await tester.pumpAndSettle();

      final askFinder = find.byKey(const ValueKey('ai_ask_mode_button'));
      expect(
        tester.widget<Material>(askFinder).color,
        equals(const Color(0xFF18181B)),
      );

      // Load non-ask session -> defaults back to unfilled Agent mode
      await tester.tap(find.byIcon(Icons.history_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Default Session'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Material>(askFinder).color,
        equals(Colors.transparent),
      );

      // While stream is in flight, tapping Ask must not toggle mode
      await tester.enterText(find.byType(TextField), 'Pending query');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      await tester.tap(askFinder);
      await tester.pump();
      expect(
        tester.widget<Material>(askFinder).color,
        equals(Colors.transparent),
      );

      streamRelease.complete();
      await tester.pumpAndSettle();
    });

    test('streamMessage emits status with intent_label and thought chunks before done', () async {
      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          final ssePayload = [
            'event: status\n',
            'data: ${jsonEncode({'status': 'searching_products', 'intent': 'product_search', 'intent_label': 'Checking catalog...'})}\n\n',
            'event: thought\n',
            'data: ${jsonEncode({'chunk': 'Inspecting variants', 'message_id': 'm-1'})}\n\n',
            'event: chunk\n',
            'data: ${jsonEncode({'chunk': 'Found iPhone 16.', 'is_final': true, 'message_id': 'm-1'})}\n\n',
            'event: done\n',
            'data: ${jsonEncode({'success': true, 'message': 'Found iPhone 16.', 'mode': 'agent', 'sources': []})}\n\n',
          ].join();
          return http.StreamedResponse(
            Stream.value(utf8.encode(ssePayload)),
            200,
            headers: {'content-type': 'text/event-stream; charset=utf-8'},
          );
        }),
      );

      final events = await AiChatService.instance
          .streamMessage('Find iPhone 16')
          .toList();

      final statusEvt = events.whereType<AiStreamStatusEvent>().single;
      expect(statusEvt.status, equals('searching_products'));
      expect(statusEvt.intent, equals('product_search'));
      expect(statusEvt.intentLabel, equals('Checking catalog...'));
      expect(statusEvt.message, equals('Checking catalog...'));

      final thoughtEvt = events.whereType<AiStreamThoughtEvent>().single;
      expect(thoughtEvt.thought, equals('Inspecting variants'));

      final doneEvt = events.whereType<AiStreamDoneEvent>().single;
      expect(doneEvt.response.message, equals('Found iPhone 16.'));
    });

    test('streamMessage handles event: message and fallback answer/reply keys', () async {
      ApiService.instance.setClientForTesting(
        MockClient.streaming((request, bodyStream) async {
          final ssePayload = [
            'event: message\n',
            'data: ${jsonEncode({'delta': 'Hello ', 'message_id': 'm-fb'})}\n\n',
            'event: message\n',
            'data: ${jsonEncode({'content': 'from fallback.', 'is_final': true})}\n\n',
            'event: done\n',
            'data: ${jsonEncode({'success': true, 'data': {'reply': 'Hello from fallback.'}, 'mode': 'ask'})}\n\n',
          ].join();
          return http.StreamedResponse(
            Stream.value(utf8.encode(ssePayload)),
            200,
            headers: {'content-type': 'text/event-stream; charset=utf-8'},
          );
        }),
      );

      final events = await AiChatService.instance
          .streamMessage('Test fallback', mode: ChatbotMode.ask)
          .toList();

      final chunks = events.whereType<AiStreamChunkEvent>().toList();
      expect(chunks.map((e) => e.chunk).join(), equals('Hello from fallback.'));
      final doneEvt = events.whereType<AiStreamDoneEvent>().single;
      expect(doneEvt.response.message, equals('Hello from fallback.'));
    });

    testWidgets(
      'Detached thinking dropdown defaults collapsed, persists preference, renders text-only job pills, and auto-scrolls with 5 suggestions',
      (tester) async {
        final sseCtrl = StreamController<List<int>>();

        ApiService.instance.setClientForTesting(
          MockClient.streaming((request, bodyStream) async {
            if (request.url.path == '/api/v1/customer/chatbot/message') {
              return http.StreamedResponse(
                sseCtrl.stream,
                200,
                headers: {'content-type': 'text/event-stream; charset=utf-8'},
              );
            }
            return http.StreamedResponse(const Stream.empty(), 404);
          }),
        );

        await tester.pumpWidget(const MaterialApp(home: AiLayout()));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Recommend a laptop');
        await tester.testTextInput.receiveAction(TextInputAction.send);
        await tester.pump();

        final longBody = List.generate(
          16,
          (i) => 'Line ${i + 1}: Detailed laptop specification comparison and pricing notes.',
        ).join('\n\n');
        final fullMessage = '$longBody\n\nFinal recommendation line!';

        sseCtrl.add(utf8.encode(
          'event: status\n'
          'data: ${jsonEncode({'status': 'searching_products', 'intent_label': 'Searching laptops...'})}\n\n',
        ));
        sseCtrl.add(utf8.encode(
          'event: thought\n'
          'data: ${jsonEncode({'chunk': 'Comparing battery life and GPU specs'})}\n\n',
        ));
        sseCtrl.add(utf8.encode(
          'event: chunk\n'
          'data: ${jsonEncode({'chunk': '$longBody\n\n', 'is_final': false})}\n\n',
        ));
        await tester.pump();

        // Collapsed by default: toggle button visible, detached card hidden
        expect(
          find.byKey(const ValueKey('ai_thinking_toggle_button')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('ai_thinking_card')), findsNothing);

        sseCtrl.add(utf8.encode(
          'event: done\n'
          'data: ${jsonEncode({
            'success': true,
            'message': fullMessage,
            'session_uuid': 'think-scroll-1',
            'jobs': ['Searching laptops...', 'Ranked top 3 deals'],
            'suggestions': [
              'Show under 50k AFN',
              'Compare ASUS vs Lenovo',
              'Check warranty terms',
              'Filter by 16GB RAM',
              'Find Kabul branches',
            ],
          })}\n\n',
        ));
        await sseCtrl.close();
        await tester.pumpAndSettle();

        // 5 recommended suggestions rendered and list auto-scrolled to bottom
        expect(find.text('Show under 50k AFN'), findsOneWidget);
        final listView = tester.widget<ListView>(find.byType(ListView).first);
        final scrollCtrl = listView.controller!;
        expect(scrollCtrl.position.maxScrollExtent, greaterThan(0));
        expect(
          scrollCtrl.position.pixels,
          greaterThanOrEqualTo(scrollCtrl.position.maxScrollExtent - 2.0),
        );
        expect(find.text('Final recommendation line!'), findsOneWidget);

        // Scroll suggestion bar horizontally to confirm all 5 chips exist
        await tester.drag(find.byType(ListView).last, const Offset(-600, 0));
        await tester.pumpAndSettle();
        expect(find.text('Find Kabul branches'), findsOneWidget);

        // Scroll chat feed back up and tap detached Thinking toggle button
        await tester.drag(find.byType(ListView).first, const Offset(0, 800));
        await tester.pumpAndSettle();
        final toggleFinder = find.byKey(const ValueKey('ai_thinking_toggle_button'));
        expect(toggleFinder, findsOneWidget);
        expect(find.byKey(const ValueKey('ai_thinking_card')), findsNothing);

        await tester.tap(toggleFinder);
        await tester.pumpAndSettle();

        final cardFinder = find.byKey(const ValueKey('ai_thinking_card'));
        expect(cardFinder, findsOneWidget);
        expect(find.text('Searching laptops...'), findsOneWidget);
        expect(find.text('Ranked top 3 deals'), findsOneWidget);
        expect(
          find.text('Comparing battery life and GPU specs'),
          findsOneWidget,
        );
        // Text-only pills inside thinking card (no spinners or checkmark icons)
        expect(
          find.descendant(
            of: cardFinder,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: cardFinder,
            matching: find.byIcon(Icons.check_circle_rounded),
          ),
          findsNothing,
        );
        expect(AiChatService.instance.thinkingExpanded, isTrue);

        // Toggle closed again updates preference back to false
        await tester.tap(toggleFinder);
        await tester.pumpAndSettle();
        expect(cardFinder, findsNothing);
        expect(AiChatService.instance.thinkingExpanded, isFalse);
      },
    );

    testWidgets(
      'Dark theme uses neutral black/dark-gray/white palette without brand colors',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const AiLayout(brandColor: Colors.teal),
          ),
        );
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, equals(Colors.black));

        final askFinder = find.byKey(const ValueKey('ai_ask_mode_button'));
        expect(
          tester.widget<Material>(askFinder).color,
          equals(Colors.transparent),
        );

        await tester.tap(askFinder);
        await tester.pumpAndSettle();

        expect(tester.widget<Material>(askFinder).color, equals(Colors.white));
      },
    );
  });
}
