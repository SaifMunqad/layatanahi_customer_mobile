import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/app_chat_input.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/customer_support_tickets_page.dart';
import 'package:layatanahi_mobile/layouts/message_layout.dart';
import 'package:layatanahi_mobile/layouts/messages/branch_chat_page.dart';
import 'package:layatanahi_mobile/layouts/messages/business_branch_thread.dart';
import 'package:layatanahi_mobile/layouts/messages/chat_message_bubble.dart';
import 'package:layatanahi_mobile/layouts/messages/support_ticket_thread_tile.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_feed_list.dart';
import 'package:layatanahi_mobile/layouts/product_detail/product_reviews_section.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/layouts/support/contact_us_page.dart';
import 'package:layatanahi_mobile/layouts/support/create_ticket_page.dart';
import 'package:layatanahi_mobile/layouts/support/help_faq_page.dart';
import 'package:layatanahi_mobile/layouts/support/ticket_thread_screen.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_deep_link_router.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

Widget _createApp({required Widget child}) {
  return MaterialApp(
    navigatorKey: AppToast.navigatorKey,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, w) => AppToastHost(child: w ?? const SizedBox.shrink()),
    home: child,
  );
}

Map<String, dynamic> _defaultHelpPayload({
  Map<String, String>? statuses,
}) {
  return {
    'success': true,
    'data': {
      'page_title': 'Frequently Asked Questions',
      'locale': 'en',
      'faqs': [
        {
          'key': 'what_is_layatanahi',
          'question': 'What is Layatanahi?',
          'answer': 'Layatanahi is an online marketplace connecting shoppers and verified merchants.',
        },
        {
          'key': 'track_order',
          'question': 'How can I track my order?',
          'answer': 'Open My Orders and tap Delivery Tracking for live updates.',
        },
      ],
      'ticket_statuses': statuses ??
          {
            'open': 'Open',
            'in_progress': 'In progress',
            'waiting_on_customer': 'Waiting on you',
            'resolved': 'Resolved',
            'closed': 'Closed',
          },
      'contact': {
        'endpoint': '/api/v1/customer/contact',
        'supported_phone_regions': ['AF', 'US', 'GB'],
        'message_max_length': 500,
      },
      'tickets': {
        'requires_auth': true,
        'list_endpoint': '/api/v1/customer/tickets',
        'create_endpoint': '/api/v1/customer/tickets',
        'message_max_length': 10000,
      },
    },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    CustomerSupportService.instance.resetForTesting();
    CustomerSupportService.instance.setApiForTesting(ApiService.instance);
    await AppController.instance.debugResetAccountRegistry();
  });

  tearDown(() async {
    AppController.instance.setCalendarType(AppCalendarType.system);
    CustomerNotificationService.instance.clearSessionState();
    CustomerDeepLinkRouter.instance.registerInboxSwitcher(null);
    CustomerSupportService.instance.resetForTesting();
    ApiService.instance.setClientForTesting(http.Client());
    await AppController.instance.debugResetAccountRegistry();
  });

  group('Settings & Profile Support Navigation', () {
    testWidgets(
      'SettingsLayout top-end support icon requires sign-in for guests and opens tickets for logged-in users',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/tickets')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': [
                    {
                      'id': 11,
                      'user_id': 7,
                      'subject': 'Package delay',
                      'reference': 'TCK-0011',
                      'status': 'open',
                      'messages_count': 2,
                      'updated_at': '2026-05-01 10:00',
                    },
                  ],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 15,
                    'total': 1,
                  },
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
          }),
        );

        // Guest user -> AuthDialog
        await tester.pumpWidget(_createApp(child: const SettingsLayout()));
        await tester.pumpAndSettle();

        final settingsBtn = find.byKey(
          const ValueKey('settings_support_tickets_button'),
        );
        expect(settingsBtn, findsOneWidget);
        await tester.tap(settingsBtn);
        await tester.pumpAndSettle();
        expect(find.byType(AuthDialog), findsOneWidget);

        // Pop AuthDialog, let the sign-in toast auto-dismiss, and sign in
        Navigator.of(tester.element(find.byType(AuthDialog))).pop();
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          firstName: 'Ahmad',
          lastName: 'Karimi',
          authToken: 'test-token',
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('settings_support_tickets_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CustomerSupportTicketsPage), findsOneWidget);
        expect(find.text('Package delay'), findsOneWidget);
        expect(find.textContaining('TCK-0011'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileLayout exposes top-end ticket icon, Help & Support -> HelpFaqPage, and Contact Us -> ContactUsPage',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/tickets')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': [],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 15,
                    'total': 0,
                  },
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
          }),
        );

        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          firstName: 'Ahmad',
          lastName: 'Karimi',
          phone: '+93700123456',
          authToken: 'test-token',
        );

        // 1. Top-end ticket icon -> CustomerSupportTicketsPage
        await tester.pumpWidget(_createApp(child: const ProfileLayout()));
        await tester.pumpAndSettle();

        final profileTicketBtn = find.byKey(
          const ValueKey('profile_support_tickets_button'),
        );
        expect(profileTicketBtn, findsOneWidget);
        await tester.tap(profileTicketBtn);
        await tester.pumpAndSettle();
        expect(find.byType(CustomerSupportTicketsPage), findsOneWidget);

        // Pop back to ProfileLayout
        Navigator.of(tester.element(find.byType(CustomerSupportTicketsPage)))
            .pop();
        await tester.pumpAndSettle();

        // 2. Support & Help tile -> HelpFaqPage
        final helpTile = find.text('Support & Help');
        await tester.scrollUntilVisible(
          helpTile,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(helpTile);
        await tester.pumpAndSettle();
        expect(find.byType(HelpFaqPage), findsOneWidget);
        expect(find.text('What is Layatanahi?'), findsOneWidget);

        Navigator.of(tester.element(find.byType(HelpFaqPage))).pop();
        await tester.pumpAndSettle();

        // 3. Contact Us tile -> ContactUsPage
        final contactTile = find.text('Contact Us');
        await tester.scrollUntilVisible(
          contactTile,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(contactTile);
        await tester.pumpAndSettle();
        expect(find.byType(ContactUsPage), findsOneWidget);
      },
    );
  });

  group('HelpFaqPage & ContactUsPage', () {
    testWidgets(
      'HelpFaqPage fetches /v1/customer/support/help without auth, renders accordion, caches ticket_statuses, and exposes bottom actions',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        String? capturedAuthHeader;
        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              capturedAuthHeader = req.headers['Authorization'];
              return http.Response(
                jsonEncode(
                  _defaultHelpPayload(
                    statuses: {
                      'open': 'Open Now',
                      'in_progress': 'Being Reviewed',
                      'waiting_on_customer': 'Your Turn',
                      'resolved': 'Solved',
                      'closed': 'Closed',
                    },
                  ),
                ),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        await tester.pumpWidget(_createApp(child: const HelpFaqPage()));
        await tester.pumpAndSettle();

        expect(capturedAuthHeader, isNull);
        expect(find.text('Frequently Asked Questions'), findsOneWidget);
        expect(find.text('What is Layatanahi?'), findsOneWidget);
        expect(find.text('How can I track my order?'), findsOneWidget);

        // First item initially expanded; expand second item
        expect(
          find.textContaining('online marketplace connecting shoppers'),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('faq_item_track_order')),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Open My Orders and tap Delivery Tracking'),
          findsOneWidget,
        );

        // Ticket statuses stored on CustomerSupportService
        expect(
          CustomerSupportService.instance.ticketStatuses['waiting_on_customer'],
          'Your Turn',
        );

        // Bottom Contact Us button opens ContactUsPage
        await tester.tap(
          find.byKey(const ValueKey('help_contact_us_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ContactUsPage), findsOneWidget);

        Navigator.of(tester.element(find.byType(ContactUsPage))).pop();
        await tester.pumpAndSettle();

        // Guest tapping My Support Tickets goes to AuthDialog
        await tester.tap(
          find.byKey(const ValueKey('help_my_tickets_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AuthDialog), findsOneWidget);
      },
    );

    testWidgets(
      'ContactUsPage pre-fills logged-in user, omits blank optionals, and handles 201, 422, and 429',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          firstName: 'Ahmad',
          lastName: 'Karimi',
          phone: '+93700123456',
          authToken: 'test-token',
        );

        int postCount = 0;
        Map<String, dynamic>? lastBody;
        String? lastAuthHeader;
        int nextStatus = 422;

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/contact') &&
                req.method == 'POST') {
              postCount++;
              lastAuthHeader = req.headers['Authorization'];
              lastBody = jsonDecode(req.body) as Map<String, dynamic>;
              if (nextStatus == 422) {
                return http.Response(
                  jsonEncode({
                    'message': 'Validation failed',
                    'errors': {
                      'email': ['Please provide a reachable email domain.'],
                    },
                  }),
                  422,
                );
              }
              if (nextStatus == 429) {
                return http.Response(
                  jsonEncode({
                    'message': 'Too many contact requests. Try again later.',
                  }),
                  429,
                );
              }
              return http.Response(
                jsonEncode({
                  'success': true,
                  'message': 'Thank you for contacting us.',
                }),
                201,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        // Host ContactUsPage behind a pushable home so we can verify pop on 201
        await tester.pumpWidget(
          _createApp(
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open_contact_host'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ContactUsPage(),
                        ),
                      );
                    },
                    child: const Text('Open Contact'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('open_contact_host')));
        await tester.pumpAndSettle();

        // Pre-filled fields
        final firstField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('contact_first_name_field')),
        );
        final lastField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('contact_last_name_field')),
        );
        final emailField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('contact_email_field')),
        );
        final phoneField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('contact_phone_field')),
        );
        expect(firstField.controller?.text, 'Ahmad');
        expect(lastField.controller?.text, 'Karimi');
        expect(emailField.controller?.text, 'ahmad@example.com');
        expect(phoneField.controller?.text, '+93700123456');

        // Clear phone and leave company blank to verify blank optional omission
        await tester.enterText(
          find.byKey(const ValueKey('contact_phone_field')),
          '',
        );
        await tester.enterText(
          find.byKey(const ValueKey('contact_message_field')),
          'Need shipping update on my order.',
        );

        // Try submitting without agreed checkbox -> blocked locally
        final submitBtn = find.byKey(const ValueKey('contact_submit_button'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(postCount, 0);
        expect(
          find.textContaining('must agree to the privacy policy'),
          findsOneWidget,
        );

        // Check agreed checkbox
        await tester.tap(find.byKey(const ValueKey('contact_agreed_checkbox')));
        await tester.pumpAndSettle();

        // 1) 422 displays server field error
        nextStatus = 422;
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(postCount, 1);
        expect(lastAuthHeader, isNull);
        expect(lastBody?.containsKey('company'), isFalse);
        expect(lastBody?.containsKey('phone_number'), isFalse);
        expect(lastBody?['agreed'], isTrue);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('contact_email_field')),
            matching: find.text('Please provide a reachable email domain.'),
          ),
          findsOneWidget,
        );

        // 2) 429 displays rate limit warning banner
        nextStatus = 429;
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(postCount, 2);
        expect(
          find.text('Too many contact requests. Try again later.'),
          findsWidgets,
        );

        // 3) 201 pops ContactUsPage
        nextStatus = 201;
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(postCount, 3);
        expect(find.byType(ContactUsPage), findsNothing);
        expect(find.byKey(const ValueKey('open_contact_host')), findsOneWidget);
      },
    );
  });

  group('Support Tickets List, Creation, Thread & Deep Link', () {
    testWidgets(
      'CustomerSupportTicketsPage filters by status, searches, paginates, uses localized statuses, and creates ticket navigating to TicketThreadScreen',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          firstName: 'Ahmad',
          lastName: 'Karimi',
          authToken: 'ticket-token',
        );

        final listRequests = <Uri>[];
        Map<String, dynamic>? createdPayload;

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(
                jsonEncode(
                  _defaultHelpPayload(
                    statuses: {
                      'open': 'Open',
                      'in_progress': 'In progress',
                      'waiting_on_customer': 'Awaiting Customer',
                      'resolved': 'Resolved',
                      'closed': 'Closed',
                    },
                  ),
                ),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets') &&
                req.method == 'GET') {
              listRequests.add(req.url);
              final page = int.tryParse(req.url.queryParameters['page'] ?? '1') ?? 1;
              final status = req.url.queryParameters['status'];
              final search = req.url.queryParameters['search'];

              if (status == 'open') {
                return http.Response(
                  jsonEncode({
                    'success': true,
                    'data': [
                      {
                        'id': 201,
                        'user_id': 7,
                        'subject': 'Open refund ticket',
                        'reference': 'TCK-0201',
                        'status': 'open',
                        'messages_count': 1,
                        'updated_at': '2026-05-02 09:00',
                      },
                    ],
                    'meta': {
                      'current_page': 1,
                      'last_page': 1,
                      'per_page': 15,
                      'total': 1,
                    },
                  }),
                  200,
                );
              }

              if (search == 'TCK-0999') {
                return http.Response(
                  jsonEncode({
                    'success': true,
                    'data': [
                      {
                        'id': 999,
                        'user_id': 7,
                        'subject': 'Invoice copy request',
                        'reference': 'TCK-0999',
                        'status': 'waiting_on_customer',
                        'messages_count': 4,
                        'updated_at': '2026-05-02 12:00',
                      },
                    ],
                    'meta': {
                      'current_page': 1,
                      'last_page': 1,
                      'per_page': 15,
                      'total': 1,
                    },
                  }),
                  200,
                );
              }

              if (page == 2) {
                return http.Response(
                  jsonEncode({
                    'success': true,
                    'data': [
                      {
                        'id': 16,
                        'user_id': 7,
                        'subject': 'Page two ticket',
                        'reference': 'TCK-0016',
                        'status': 'resolved',
                        'messages_count': 3,
                        'updated_at': '2026-05-01 08:00',
                      },
                    ],
                    'meta': {
                      'current_page': 2,
                      'last_page': 2,
                      'per_page': 15,
                      'total': 16,
                    },
                  }),
                  200,
                );
              }

              // Page 1 default: 15 items so list scrolls and triggers page 2
              final items = List.generate(15, (i) {
                final id = i + 1;
                return {
                  'id': id,
                  'user_id': 7,
                  'subject': 'Ticket Item $id',
                  'reference': 'TCK-00${id.toString().padLeft(2, '0')}',
                  'status': id == 1 ? 'waiting_on_customer' : 'open',
                  'messages_count': id,
                  'updated_at': '2026-05-01 09:00',
                };
              });
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': items,
                  'meta': {
                    'current_page': 1,
                    'last_page': 2,
                    'per_page': 15,
                    'total': 16,
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets') &&
                req.method == 'POST') {
              createdPayload = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response(
                jsonEncode({
                  'success': true,
                  'message': 'Ticket created',
                  'data': {
                    'id': 555,
                    'user_id': 7,
                    'subject': createdPayload!['subject'],
                    'reference': 'TCK-0555',
                    'status': 'open',
                    'can_reply': true,
                  },
                }),
                201,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets/555')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 555,
                    'user_id': 7,
                    'subject': 'Damaged item delivered',
                    'reference': 'TCK-0555',
                    'status': 'open',
                    'can_reply': true,
                    'messages': [
                      {
                        'id': 1,
                        'user_id': 7,
                        'message': 'Box arrived crushed.',
                        'created_at': '2026-05-02 14:00',
                        'user': {'id': 7, 'first_name': 'Ahmad'},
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

        await tester.pumpWidget(
          _createApp(child: const CustomerSupportTicketsPage()),
        );
        await tester.pumpAndSettle();

        // Localized ticket_statuses label from Help API
        expect(find.text('Ticket Item 1'), findsOneWidget);
        expect(find.text('Awaiting Customer'), findsWidgets);

        // Scroll down to trigger pagination page 2
        final listView = find.byType(ListView).last;
        await tester.fling(listView, const Offset(0, -1500), 2000);
        await tester.pumpAndSettle();
        expect(
          listRequests.any((u) => u.queryParameters['page'] == '2'),
          isTrue,
        );
        await tester.scrollUntilVisible(
          find.text('Page two ticket'),
          400,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Page two ticket'), findsOneWidget);

        // Tap status filter chip: open
        await tester.tap(find.byKey(const ValueKey('ticket_filter_open')));
        await tester.pumpAndSettle();
        expect(find.text('Open refund ticket'), findsOneWidget);

        // Clear filter back to All and submit search query
        await tester.tap(find.byKey(const ValueKey('ticket_filter_all')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('tickets_search_field')),
          'TCK-0999',
        );
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(find.text('Invoice copy request'), findsOneWidget);

        // Create ticket -> navigates straight to TicketThreadScreen(555)
        await tester.tap(find.byKey(const ValueKey('tickets_new_button')));
        await tester.pumpAndSettle();
        expect(find.byType(CreateSupportTicketPage), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('create_ticket_subject_field')),
          'Damaged item delivered',
        );
        await tester.enterText(
          find.byKey(const ValueKey('create_ticket_message_field')),
          'Box arrived crushed.',
        );
        await tester.tap(
          find.byKey(const ValueKey('create_ticket_submit_button')),
        );
        await tester.pumpAndSettle();

        expect(createdPayload?['subject'], 'Damaged item delivered');
        expect(createdPayload?['message'], 'Box arrived crushed.');
        expect(find.byType(TicketThreadScreen), findsOneWidget);
        expect(find.textContaining('TCK-0555'), findsOneWidget);
        expect(find.text('Box arrived crushed.'), findsOneWidget);
      },
    );

    testWidgets(
      'TicketThreadScreen aligns customer vs support messages, reopens waiting_on_customer on reply, and blocks replies on closed tickets',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppController.instance.login(
          userId: 42,
          email: 'ahmad@example.com',
          username: 'ahmad',
          firstName: 'Ahmad',
          lastName: 'Karimi',
          authToken: 'thread-token',
        );

        bool returnClosed = false;

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/tickets/77') &&
                req.method == 'GET') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 77,
                    'user_id': 42,
                    'subject': 'Payment verification',
                    'reference': 'TCK-0077',
                    'status': returnClosed ? 'closed' : 'waiting_on_customer',
                    'can_reply': !returnClosed,
                    'messages': [
                      {
                        'id': 1,
                        'user_id': 42,
                        'message': 'Here is my order ID.',
                        'created_at': '2026-05-01 10:00',
                        'user': {'id': 42, 'first_name': 'Ahmad'},
                      },
                      {
                        'id': 2,
                        'user_id': 999,
                        'message': 'Please confirm the last 4 digits.',
                        'created_at': '2026-05-01 10:15',
                        'user': {'id': 999, 'first_name': 'Sara'},
                      },
                    ],
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets/77/replies') &&
                req.method == 'POST') {
              final body = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 3,
                    'ticket_id': 77,
                    'user_id': 42,
                    'message': body['message'],
                    'created_at': '2026-05-01 10:30',
                    'user': {'id': 42, 'first_name': 'Ahmad'},
                  },
                }),
                201,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        await tester.pumpWidget(
          _createApp(
            child: const TicketThreadScreen(
              ticketId: 77,
              initialTicket: {
                'id': 77,
                'subject': 'Payment verification',
                'reference': 'TCK-0077',
                'status': 'waiting_on_customer',
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Customer vs Support alignment without sender name labels
        expect(find.text('You'), findsNothing);
        expect(find.text('Sara'), findsNothing);
        final bubbles = tester
            .widgetList<ChatMessageBubble>(find.byType(ChatMessageBubble))
            .toList();
        expect(bubbles.length, 2);
        expect(bubbles[0].isUser, isTrue);
        expect(bubbles[1].isUser, isFalse);
        expect(find.text('Waiting on you'), findsOneWidget);

        // Send reply -> appends message and reopens ticket status to Open
        await tester.enterText(
          find.byKey(const ValueKey('ticket_reply_field')),
          'Last 4 digits are 4321.',
        );
        await tester.tap(
          find.byKey(const ValueKey('ticket_send_reply_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Last 4 digits are 4321.'), findsOneWidget);
        expect(find.text('Open'), findsOneWidget);

        // Closed ticket hides reply box and renders closed banner
        returnClosed = true;
        await tester.pumpWidget(
          _createApp(
            child: const TicketThreadScreen(
              key: ValueKey('closed_thread'),
              ticketId: 77,
              initialTicket: {
                'id': 77,
                'subject': 'Payment verification',
                'reference': 'TCK-0077',
                'status': 'closed',
                'can_reply': false,
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('ticket_reply_field')), findsNothing);
        expect(find.byKey(const ValueKey('ticket_closed_banner')), findsOneWidget);
        expect(find.text('This ticket is closed'), findsOneWidget);
      },
    );

    testWidgets(
      'TicketThreadScreen switches to closed banner on 403 reply rejection',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppController.instance.login(
          userId: 42,
          email: 'ahmad@example.com',
          username: 'ahmad',
          authToken: 'thread-token',
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/tickets/88') &&
                req.method == 'GET') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 88,
                    'user_id': 42,
                    'subject': 'Old ticket',
                    'reference': 'TCK-0088',
                    'status': 'open',
                    'can_reply': true,
                    'messages': [],
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets/88/replies') &&
                req.method == 'POST') {
              return http.Response(
                jsonEncode({
                  'success': false,
                  'message': 'Ticket was closed by support.',
                }),
                403,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        await tester.pumpWidget(
          _createApp(
            child: const TicketThreadScreen(
              ticketId: 88,
              initialTicket: {
                'id': 88,
                'subject': 'Old ticket',
                'reference': 'TCK-0088',
                'status': 'open',
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('ticket_reply_field')),
          'Are you still there?',
        );
        await tester.tap(
          find.byKey(const ValueKey('ticket_send_reply_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('ticket_closed_banner')), findsOneWidget);
        expect(find.byKey(const ValueKey('ticket_reply_field')), findsNothing);
      },
    );

    testWidgets(
      'customer_ticket_detail deep link opens CustomerSupportTicketsPage and TicketThreadScreen',
      (tester) async {
        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          authToken: 'dl-token',
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/tickets') &&
                req.method == 'GET') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': [
                    {
                      'id': 99,
                      'user_id': 7,
                      'subject': 'Deep link ticket',
                      'reference': 'TCK-0099',
                      'status': 'in_progress',
                      'messages_count': 1,
                      'updated_at': '2026-05-02 10:00',
                    },
                  ],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 15,
                    'total': 1,
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets/99')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 99,
                    'user_id': 7,
                    'subject': 'Deep link ticket',
                    'reference': 'TCK-0099',
                    'status': 'in_progress',
                    'can_reply': true,
                    'messages': [
                      {
                        'id': 10,
                        'user_id': 1,
                        'message': 'Support team is investigating.',
                        'created_at': '2026-05-02 10:05',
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

        await tester.pumpWidget(
          _createApp(child: const Scaffold(body: SizedBox())),
        );
        await tester.pumpAndSettle();

        await CustomerDeepLinkRouter.instance.handleNotificationTap(
          deepLink: {'screen': 'customer_ticket_detail', 'ticket_id': 99},
        );
        await tester.pumpAndSettle();

        expect(find.byType(TicketThreadScreen), findsOneWidget);
        expect(find.text('Deep link ticket'), findsOneWidget);
        expect(find.text('Support team is investigating.'), findsOneWidget);
        expect(find.text('Support team'), findsNothing);
        expect(find.text('You'), findsNothing);
        expect(
          find.byKey(const ValueKey('ticket_support_notice_banner')),
          findsOneWidget,
        );
        expect(find.byType(AppChatInput), findsOneWidget);
      },
    );
  });

  group('Messages Inbox Support Integration & Unified Chat Bubble', () {
    testWidgets(
      'MessageLayout shows user tickets with Support filter chip and opens unified TicketThreadScreen',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          firstName: 'Ahmad',
          lastName: 'Karimi',
          authToken: 'msg-token',
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/tickets') &&
                req.method == 'GET') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': [
                    {
                      'id': 301,
                      'user_id': 7,
                      'subject': 'Warranty check',
                      'reference': 'TCK-0301',
                      'status': 'open',
                      'messages_count': 2,
                      'updated_at': '2026-05-03 11:00',
                    },
                  ],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 20,
                    'total': 1,
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets/301')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 301,
                    'user_id': 7,
                    'subject': 'Warranty check',
                    'reference': 'TCK-0301',
                    'status': 'open',
                    'can_reply': true,
                    'messages': [
                      {
                        'id': 1,
                        'user_id': 7,
                        'message': 'Is my device under warranty?',
                        'created_at': '2026-05-03 11:00',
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

        await tester.pumpWidget(_createApp(child: const MessageLayout()));
        await tester.pumpAndSettle();

        expect(find.byType(SupportTicketThreadTile), findsOneWidget);
        expect(find.text('Warranty check'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('messages_support_center_card')),
          findsOneWidget,
        );
        expect(find.text('Under Development • Coming Soon'), findsNothing);
        expect(find.textContaining('Shar-e-Naw Branch'), findsNothing);

        // Tap ticket tile -> opens unified TicketThreadScreen
        await tester.tap(
          find.byKey(const ValueKey('messages_support_ticket_301')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TicketThreadScreen), findsOneWidget);
        expect(
          find.byKey(const ValueKey('ticket_support_notice_banner')),
          findsOneWidget,
        );
        expect(
          find.text('Messages are sent directly to Layatanahi Support'),
          findsOneWidget,
        );
        expect(find.byType(AppChatInput), findsOneWidget);
        expect(find.byType(ChatMessageBubble), findsOneWidget);

        // Return to MessageLayout and open full CustomerSupportTicketsPage via View All
        Navigator.of(tester.element(find.byType(TicketThreadScreen))).pop();
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('messages_view_all_tickets')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CustomerSupportTicketsPage), findsOneWidget);
      },
    );

    testWidgets(
      'MessageLayout shows Support Center card and support/contact CTAs when user has no tickets',
      (tester) async {
        AppController.instance.login(
          userId: 7,
          email: 'ahmad@example.com',
          username: 'ahmad',
          authToken: 'msg-empty-token',
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/tickets')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': [],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 20,
                    'total': 0,
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        await tester.pumpWidget(_createApp(child: const MessageLayout()));
        await tester.pumpAndSettle();

        expect(find.byType(SupportTicketThreadTile), findsNothing);
        expect(
          find.byKey(const ValueKey('messages_support_center_card')),
          findsOneWidget,
        );
        expect(find.text('Under Development • Coming Soon'), findsNothing);
        expect(
          find.byKey(const ValueKey('messages_open_support_tickets_cta')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('messages_contact_us_cta')),
          findsOneWidget,
        );
        expect(find.textContaining('Shar-e-Naw Branch'), findsNothing);
      },
    );

    testWidgets(
      'BranchChatPage renders outgoing user messages using ticket ChatMessageBubble style',
      (tester) async {
        final thread = initialBusinessBranchThreads().first;

        await tester.pumpWidget(
          _createApp(child: BranchChatPage(thread: thread)),
        );
        await tester.pumpAndSettle();

        // Send a message in normal branch chat
        await tester.enterText(find.byType(TextField), 'Do you deliver today?');
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pumpAndSettle();

        // Outgoing user bubble has the ticket message user bubble styling without sender name labels
        expect(find.text('Do you deliver today?'), findsOneWidget);
        expect(find.text('You'), findsNothing);
        expect(find.byType(ChatMessageBubble), findsWidgets);
        final sentBubble = tester.widget<ChatMessageBubble>(
          find.ancestor(
            of: find.text('Do you deliver today?'),
            matching: find.byType(ChatMessageBubble),
          ),
        );
        expect(sentBubble.isUser, isTrue);
      },
    );

    testWidgets(
      'AppChatInput centers input pill with send button on 1 line and grows up to 4 lines on newlines',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        String? submittedText;

        await tester.pumpWidget(
          _createApp(
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: AppChatInput(
                  inputKey: const ValueKey('centered_chat_input'),
                  sendButtonKey: const ValueKey('centered_chat_send'),
                  controller: controller,
                  onSend: (v) => submittedText = v,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final textField = tester.widget<TextField>(
          find.byKey(const ValueKey('centered_chat_input')),
        );
        expect(textField.minLines, 1);
        expect(textField.maxLines, 4);
        expect(textField.textInputAction, TextInputAction.newline);
        expect(textField.keyboardType, TextInputType.multiline);

        final sendButtonFinder = find.byKey(
          const ValueKey('centered_chat_send'),
        );
        final inputBoxFinder = find.descendant(
          of: find.byType(AppChatInput),
          matching: find.byWidgetPredicate(
            (w) => w is Container && w.constraints?.minHeight == 44,
          ),
        );

        final singleLineBox = tester.getRect(inputBoxFinder);
        final sendRect = tester.getRect(sendButtonFinder);

        expect(sendRect.width, 44.0);
        expect(sendRect.height, 44.0);
        expect(singleLineBox.height, 44.0);
        expect((singleLineBox.center.dy - sendRect.center.dy).abs(), lessThan(1.0));

        // Adding newlines expands the input box height smoothly up to 4 lines
        await tester.enterText(
          find.byKey(const ValueKey('centered_chat_input')),
          'Line 1\nLine 2',
        );
        await tester.pumpAndSettle();
        final twoLineBox = tester.getRect(inputBoxFinder);
        expect(twoLineBox.height, greaterThan(singleLineBox.height));

        await tester.enterText(
          find.byKey(const ValueKey('centered_chat_input')),
          'L1\nL2\nL3\nL4',
        );
        await tester.pumpAndSettle();
        final fourLineBox = tester.getRect(inputBoxFinder);
        expect(fourLineBox.height, greaterThan(twoLineBox.height));

        // Beyond 4 lines, height stops growing and scrolls internally
        await tester.enterText(
          find.byKey(const ValueKey('centered_chat_input')),
          'L1\nL2\nL3\nL4\nL5\nL6',
        );
        await tester.pumpAndSettle();
        final sixLineBox = tester.getRect(inputBoxFinder);
        expect(sixLineBox.height, closeTo(fourLineBox.height, 0.5));

        await tester.tap(sendButtonFinder);
        expect(submittedText, 'L1\nL2\nL3\nL4\nL5\nL6');
      },
    );

    testWidgets(
      'TicketThreadScreen, MessageLayout, NotificationFeedList, and ProductReviewsSection auto-format dates to preferred calendar',
      (tester) async {
        AppController.instance.login(
          userId: 5,
          email: 'cust@example.com',
          username: 'cust',
          authToken: 'token-123',
        );
        AppController.instance.setCalendarType(AppCalendarType.solarHijri);

        const rawTimestamp = '2026-05-01 10:00';
        final expectedSolar = AppDateFormatter.formatDateTime(
          rawTimestamp,
          locale: const Locale('en'),
          calendarType: AppCalendarType.solarHijri,
        );
        final expectedHijri = AppDateFormatter.formatDateTime(
          rawTimestamp,
          locale: const Locale('en'),
          calendarType: AppCalendarType.islamicHijri,
        );
        final expectedSolarDateOnly = AppDateFormatter.formatDateTime(
          rawTimestamp,
          locale: const Locale('en'),
          calendarType: AppCalendarType.solarHijri,
          includeTime: false,
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/support/help')) {
              return http.Response(jsonEncode(_defaultHelpPayload()), 200);
            }
            if (req.url.path.endsWith('/v1/customer/tickets')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': [
                    {
                      'id': 88,
                      'reference': 'TCK-0088',
                      'subject': 'Calendar test ticket',
                      'status': 'open',
                      'can_reply': true,
                      'messages_count': 1,
                      'updated_at': rawTimestamp,
                    },
                  ],
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/tickets/88')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'id': 88,
                    'user_id': 5,
                    'reference': 'TCK-0088',
                    'subject': 'Calendar test ticket',
                    'status': 'open',
                    'can_reply': true,
                    'updated_at': rawTimestamp,
                    'messages': [
                      {
                        'id': 1,
                        'user_id': 5,
                        'message': 'Checking calendar format',
                        'created_at': rawTimestamp,
                      },
                    ],
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/v1/customer/notifications/feed')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'unreadCount': 0,
                  'data': {
                    'notifications': [
                      {
                        'id': 10,
                        'portal': 'customer',
                        'section': 'orders',
                        'category': 'orders',
                        'title': 'Order Shipped',
                        'body': 'Your order is on the way.',
                        'is_read': true,
                        'created_at': rawTimestamp,
                      },
                    ],
                    'meta': {'current_page': 1, 'last_page': 1},
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        );

        // 1. TicketThreadScreen formats message time to Solar Hijri and reacts to calendar changes
        await tester.pumpWidget(
          _createApp(
            child: const TicketThreadScreen(
              ticketId: 88,
              initialTicket: {
                'id': 88,
                'reference': 'TCK-0088',
                'subject': 'Calendar test ticket',
                'status': 'open',
                'updated_at': rawTimestamp,
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(expectedSolar), findsOneWidget);
        expect(find.text(rawTimestamp), findsNothing);

        AppController.instance.setCalendarType(AppCalendarType.islamicHijri);
        await tester.pumpAndSettle();

        expect(find.text(expectedHijri), findsOneWidget);
        expect(find.text(expectedSolar), findsNothing);

        // 2. MessageLayout rebuilds ticket tile time when calendar preference changes
        AppController.instance.setCalendarType(AppCalendarType.solarHijri);
        await tester.pumpWidget(_createApp(child: const MessageLayout()));
        await tester.pumpAndSettle();

        expect(find.text(expectedSolar), findsOneWidget);

        AppController.instance.setCalendarType(AppCalendarType.islamicHijri);
        await tester.pumpAndSettle();

        expect(find.text(expectedHijri), findsOneWidget);

        // 3. NotificationFeedList & ProductReviewsSection format timestamps to user's preferred calendar
        AppController.instance.setCalendarType(AppCalendarType.solarHijri);
        await CustomerNotificationService.instance.fetchFeed();

        await tester.pumpWidget(
          _createApp(
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: NotificationFeedList(
                        items: CustomerNotificationService.instance.feed,
                        selectedFilter: 'all',
                        locale: const Locale('en'),
                        horizontalPadding: 16,
                        brandColor: Colors.cyan,
                        isDark: false,
                        service: CustomerNotificationService.instance,
                        onRefresh: () async {},
                        onTapItem: (_) async {},
                      ),
                    ),
                    ProductReviewsSection(
                      reviewsCount: 1,
                      liveReviews: const [
                        {
                          'author_name': 'Ahmad',
                          'review': 'Great quality!',
                          'created_at': rawTimestamp,
                        },
                      ],
                      isLoadingLiveDetails: false,
                      isDark: false,
                      cardBg: Colors.white,
                      borderColor: Colors.grey.shade300,
                      subtextColor: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(expectedSolar), findsOneWidget);
        expect(find.text(expectedSolarDateOnly), findsOneWidget);
        expect(find.text('2026-05-01'), findsNothing);
      },
    );
  });
}
