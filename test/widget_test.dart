import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/components/components.dart';

void main() {
  group('Unified Components Smoke Tests', () {
    testWidgets('AppCard renders child and responds to tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppCard(
              onTap: () => tapped = true,
              child: const Text('Test Card Content'),
            ),
          ),
        ),
      );

      expect(find.text('Test Card Content'), findsOneWidget);
      await tester.tap(find.text('Test Card Content'));
      expect(tapped, isTrue);
    });

    testWidgets('AppEntityTile renders title, subtitle, badge and verified icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppEntityTile(
              title: 'Tech Store',
              subtitle: 'Kabul, Afghanistan',
              badge: 'FEATURED',
              isVerified: true,
              trailing: const Icon(Icons.arrow_forward),
            ),
          ),
        ),
      );

      expect(find.text('Tech Store'), findsOneWidget);
      expect(find.text('Kabul, Afghanistan'), findsOneWidget);
      expect(find.text('FEATURED'), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('SellerAvatar renders initial when imageUrl is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SellerAvatar(
              sellerBusiness: 'Kabul Tech Hub',
            ),
          ),
        ),
      );

      expect(find.text('K'), findsOneWidget);
    });

    testWidgets('BottomSheetHandle renders with default dimensions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BottomSheetHandle(),
          ),
        ),
      );

      expect(find.byType(BottomSheetHandle), findsOneWidget);
    });

    testWidgets('SectionHeader renders title and action text with tap handler', (tester) async {
      bool actionClicked = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SectionHeader(
              title: 'Trending Items',
              actionText: 'View All',
              onAction: () => actionClicked = true,
            ),
          ),
        ),
      );

      expect(find.text('Trending Items'), findsOneWidget);
      expect(find.text('View All'), findsOneWidget);
      await tester.tap(find.text('View All'));
      expect(actionClicked, isTrue);
    });

    testWidgets('PriceTag renders price cleanly without overflow', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 140,
              child: PriceTag(
                price: '24,500 AFN',
                oldPrice: '28,000 AFN',
                isDark: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('24,500'), findsOneWidget);
      expect(find.text('AFN'), findsOneWidget);
      expect(find.text('28,000 AFN'), findsOneWidget);
    });

    testWidgets('AppSegmentedTabs switches selection', (tester) async {
      String selected = 'one';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return AppSegmentedTabs<String>(
                  items: const [
                    SegmentItem(value: 'one', label: 'Tab 1'),
                    SegmentItem(value: 'two', label: 'Tab 2'),
                  ],
                  selectedValue: selected,
                  onSelected: (val) => setState(() => selected = val),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Tab 1'), findsOneWidget);
      expect(find.text('Tab 2'), findsOneWidget);
      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();
      expect(selected, equals('two'));
    });

    testWidgets('AppPageHeader renders title, subtitle and 1 or 2 action buttons', (tester) async {
      bool button1Tapped = false;
      bool button2Tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppPageHeader(
              title: 'Notifications',
              subtitle: 'Your activity alerts',
              actions: [
                IconButton(
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => button1Tapped = true,
                ),
                TextButton(
                  onPressed: () => button2Tapped = true,
                  child: const Text('Mark read'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Your activity alerts'), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      expect(find.text('Mark read'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      expect(button1Tapped, isTrue);

      await tester.tap(find.text('Mark read'));
      expect(button2Tapped, isTrue);
    });

    testWidgets('AppPageHeader unconstrained vs custom maxWidth', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppPageHeader(
              title: 'Discover',
            ),
          ),
        ),
      );

      // By default maxWidth is null (unconstrained full width)
      expect(
        find.descendant(
          of: find.byType(AppPageHeader),
          matching: find.byType(ConstrainedBox),
        ),
        findsNothing,
      );

      // When maxWidth is specified, ConstrainedBox is applied
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppPageHeader(
              title: 'Discover',
              maxWidth: 800,
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(AppPageHeader),
          matching: find.byType(ConstrainedBox),
        ),
        findsOneWidget,
      );
    });

    testWidgets('AppChatInput renders hint and triggers onSend on button tap', (tester) async {
      String sentMessage = '';
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppChatInput(
              controller: controller,
              hintText: 'Type something...',
              onSend: (val) => sentMessage = val,
            ),
          ),
        ),
      );

      expect(find.text('Type something...'), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Hello Layatanahi');
      await tester.tap(find.byIcon(Icons.send_rounded));
      expect(sentMessage, equals('Hello Layatanahi'));
    });

    testWidgets('flyProductToCart runs without error when targetKey is provided', (tester) async {
      final cartKey = GlobalKey();
      bool completed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(
                  key: cartKey,
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {},
                ),
              ],
            ),
            body: Builder(
              builder: (ctx) {
                return ElevatedButton(
                  onPressed: () {
                    flyProductToCart(
                      context: ctx,
                      product: const Product(
                        id: 'test-p',
                        name: 'Test Product',
                        model: 'Model X',
                        sellerBusiness: 'Test Seller',
                        price: '500',
                        category: 'Test',
                        fallbackIcon: Icons.shopping_bag_outlined,
                      ),
                      brandColor: Colors.cyan,
                      targetKey: cartKey,
                      onComplete: () => completed = true,
                    );
                  },
                  child: const Text('Add'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Add'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(completed, isTrue);
    });

    testWidgets('AppChatInput matches horizontalPadding when specified', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppChatInput(
              controller: controller,
              horizontalPadding: 42.0,
              onSend: (_) {},
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(AppChatInput),
          matching: find.byWidgetPredicate(
            (w) => w is Padding && w.padding == const EdgeInsets.fromLTRB(42.0, 8, 42.0, 8),
          ),
        ),
        findsOneWidget,
      );
    });
  });
}
