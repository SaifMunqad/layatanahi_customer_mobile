import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/customer_join_requests_page.dart';
import 'package:layatanahi_mobile/layouts/customer_support_tickets_page.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Handles Customer deep links (`deep_link` object or JSON string from FCM / feed)
/// and falls back to `action_url` or the Notifications Inbox tab.
class CustomerDeepLinkRouter {
  CustomerDeepLinkRouter._();
  static final CustomerDeepLinkRouter instance = CustomerDeepLinkRouter._();

  VoidCallback? _openInboxCallback;
  Map<String, dynamic>? _pendingTapPayload;

  /// Registers a callback invoked when fallback routing needs to switch the
  /// main shell to the Notifications Inbox tab.
  void registerInboxSwitcher(VoidCallback? callback) {
    _openInboxCallback = callback;
  }

  /// Flushes any cold-start notification tap that arrived before the navigator
  /// mounted its first route.
  void flushPendingNavigation() {
    final pending = _pendingTapPayload;
    if (pending == null) return;
    _pendingTapPayload = null;
    handleNotificationTap(
      deepLink: pending['deep_link'],
      actionUrl: pending['action_url']?.toString(),
    );
  }

  /// Parses `raw` (either a `Map` or a JSON-encoded string) into a `Map<String, dynamic>`.
  static Map<String, dynamic>? parseDeepLink(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}
    }
    return null;
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }

  /// Routes to the native screen matching `deep_link.screen` (or falls back to
  /// `actionUrl` / Notifications Inbox).
  Future<void> handleNotificationTap({
    dynamic deepLink,
    String? actionUrl,
  }) async {
    if (AppToast.navigatorKey.currentState == null ||
        AppToast.navigatorKey.currentContext == null) {
      _pendingTapPayload = <String, dynamic>{
        'deep_link': deepLink,
        'action_url': actionUrl,
      };
      return;
    }

    final parsed = parseDeepLink(deepLink);
    final screen = parsed?['screen']?.toString().trim() ?? '';

    if (screen.isNotEmpty) {
      final handled = await _routeByScreen(
        screen: screen,
        params: parsed!,
      );
      if (handled) return;
    }

    // Fallback: inspect actionUrl if supported
    final url = actionUrl?.trim() ?? '';
    if (url.isNotEmpty) {
      final handled = await _routeByActionUrl(actionUrl: url);
      if (handled) return;
    }

    // Final fallback: switch to Notifications Inbox
    AppToast.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _openInboxCallback?.call();
  }

  Future<bool> _routeByScreen({
    required String screen,
    required Map<String, dynamic> params,
  }) async {
    Future<NavigatorState?> ensureSignedInNav() async {
      if (!AppController.instance.isLoggedIn) {
        final ctx = AppToast.navigatorKey.currentContext;
        if (ctx == null || !ctx.mounted) return null;
        if (!await requireSignIn(ctx)) return null;
      }
      return AppToast.navigatorKey.currentState;
    }

    switch (screen) {
      case 'customer_order_detail':
        final nav = await ensureSignedInNav();
        if (nav == null) return true;
        final orderId = _parseInt(params['order_id'] ?? params['entity_id']);
        nav.push(
          RtlSlideRoute(
            page: MyOrdersPage(
              brandColor: Colors.cyan,
              initialTabIndex: 0,
              initialOrderId: orderId,
              initialOpenTracking: false,
            ),
          ),
        );
        return true;

      case 'customer_order_tracking':
        final nav = await ensureSignedInNav();
        if (nav == null) return true;
        final orderId = _parseInt(params['order_id'] ?? params['entity_id']);
        nav.push(
          RtlSlideRoute(
            page: MyOrdersPage(
              brandColor: Colors.cyan,
              initialTabIndex: 1,
              initialOrderId: orderId,
              initialOpenTracking: true,
            ),
          ),
        );
        return true;

      case 'customer_ticket_detail':
        final nav = await ensureSignedInNav();
        if (nav == null) return true;
        final ticketId = _parseInt(params['ticket_id'] ?? params['entity_id']);
        nav.push(
          RtlSlideRoute(
            page: CustomerSupportTicketsPage(
              brandColor: Colors.cyan,
              initialTicketId: ticketId,
            ),
          ),
        );
        return true;

      case 'join_requests':
        final nav = await ensureSignedInNav();
        if (nav == null) return true;
        final requestId =
            _parseInt(params['request_id'] ?? params['entity_id']);
        nav.push(
          RtlSlideRoute(
            page: CustomerJoinRequestsPage(
              brandColor: Colors.cyan,
              initialRequestId: requestId,
            ),
          ),
        );
        return true;

      default:
        return false;
    }
  }

  Future<bool> _routeByActionUrl({
    required String actionUrl,
  }) async {
    final normalized = actionUrl.toLowerCase();
    final orderTrackingMatch =
        RegExp(r'/orders/(\d+)/tracking').firstMatch(normalized);
    if (orderTrackingMatch != null) {
      final orderId = int.tryParse(orderTrackingMatch.group(1) ?? '');
      return _routeByScreen(
        screen: 'customer_order_tracking',
        params: {'order_id': orderId},
      );
    }

    final orderMatch = RegExp(r'/orders/(\d+)').firstMatch(normalized);
    if (orderMatch != null) {
      final orderId = int.tryParse(orderMatch.group(1) ?? '');
      return _routeByScreen(
        screen: 'customer_order_detail',
        params: {'order_id': orderId},
      );
    }

    final ticketMatch =
        RegExp(r'/(?:support[-_]?tickets?|tickets)/(\d+)').firstMatch(normalized);
    if (ticketMatch != null) {
      final ticketId = int.tryParse(ticketMatch.group(1) ?? '');
      return _routeByScreen(
        screen: 'customer_ticket_detail',
        params: {'ticket_id': ticketId},
      );
    }

    if (normalized.contains('join-request') ||
        normalized.contains('join_request')) {
      final idMatch = RegExp(r'/(\d+)').firstMatch(normalized);
      final reqId = int.tryParse(idMatch?.group(1) ?? '');
      return _routeByScreen(
        screen: 'join_requests',
        params: {'request_id': reqId},
      );
    }

    return false;
  }
}
