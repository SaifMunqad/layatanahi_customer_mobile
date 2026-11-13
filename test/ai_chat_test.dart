import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/ai_layout.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiChatService Tests', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      ApiConfig.setCustomBaseUrl(null);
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
        expect(request.url.path, equals('/api/v1/customer/chatbot/clear-history'));
        return http.Response(jsonEncode({'success': true}), 200);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await AiChatService.instance.clearHistory();
      expect(result, isTrue);
      expect(AiChatService.instance.activeSessionUuid, isNull);
    });
  });

  group('AiLayout Widget Tests', () {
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

      // Pump to process message
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      // Verify user message and AI response rendered
      expect(find.text('Sony headphones'), findsOneWidget);
      expect(find.text('Here is the Sony WH-1000XM5 headphones:'), findsOneWidget);

      // Verify product card rendered
      expect(find.text('RECOMMENDED PRODUCTS'), findsOneWidget);
      expect(find.text('Sony WH-1000XM5'), findsOneWidget);
      expect(find.text('24,500 AFN'), findsOneWidget);

      // Dynamic suggestions updated
      expect(find.text('Check colors'), findsOneWidget);
      expect(find.text('Warranty terms'), findsOneWidget);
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

      // Verify MarkdownBody is rendered
      expect(find.byType(MarkdownBody), findsAtLeastNWidgets(1));

      // Verify Table widget is rendered from markdown table
      expect(find.byType(Table), findsOneWidget);
      expect(find.text('Galaxy S24 Ultra'), findsOneWidget);
      expect(find.text('85,000 AFN'), findsOneWidget);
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
}
