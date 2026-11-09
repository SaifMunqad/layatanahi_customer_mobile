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
  });
}
