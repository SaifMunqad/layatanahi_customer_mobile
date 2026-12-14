import 'dart:math' as math;

import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Parsed page payload from a paginated Laravel/REST endpoint.
class ParsedPage<T> {
  /// Items decoded for this page.
  final List<T> items;

  /// Current 1-based page number reported by the backend.
  final int currentPage;

  /// Last available 1-based page number.
  final int lastPage;

  /// Items per page configured on the backend.
  final int perPage;

  /// Total number of matching records across all pages.
  final int total;

  /// Whether the server responded with `304 Not Modified`.
  final bool isNotModified;

  /// Optional HTTP `ETag` returned by the server for conditional revalidation.
  final String? etag;

  /// Creates a [ParsedPage].
  const ParsedPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.isNotModified = false,
    this.etag,
  });

  /// Sentinel instance representing an HTTP 304 Not Modified response.
  const ParsedPage.notModified({this.etag})
    : items = const [],
      currentPage = 1,
      lastPage = 1,
      perPage = 0,
      total = 0,
      isNotModified = true;
}

int? _asInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  if (value == null) {
    return null;
  }
  return int.tryParse(value.toString());
}

/// Parses standard paginated REST payloads (wrapping `data`, `meta`,
/// `pagination`, `links`, or flat lists) using [itemParser].
ParsedPage<T>? parsePaginatedPayload<T>(
  dynamic body, {
  required int requestedPage,
  required T Function(Map<String, dynamic>) itemParser,
  String? alternateListKey,
  String? etag,
}) {
  if (body is List) {
    final items = body
        .whereType<Map>()
        .map((m) => itemParser(Map<String, dynamic>.from(m)))
        .toList();
    return ParsedPage<T>(
      items: items,
      currentPage: requestedPage,
      lastPage: requestedPage,
      perPage: items.length,
      total: items.length,
      etag: etag,
    );
  }

  if (body is! Map) {
    return null;
  }
  final root = Map<String, dynamic>.from(body);
  var dataNode = root['data'];
  if (dataNode is Map &&
      dataNode['data'] is Map &&
      (dataNode['data']['data'] is List || dataNode['data']['items'] is List)) {
    dataNode = dataNode['data'];
  }

  List<dynamic>? rawList;
  Map<String, dynamic>? container;
  Map<String, dynamic> meta = const {};

  final rootMeta = root['meta'] is Map
      ? Map<String, dynamic>.from(root['meta'] as Map)
      : (root['pagination'] is Map
          ? Map<String, dynamic>.from(root['pagination'] as Map)
          : null);

  if (dataNode is Map) {
    container = Map<String, dynamic>.from(dataNode);
    final candidate =
        container['data'] ??
        container['items'] ??
        container['results'] ??
        (alternateListKey != null ? container[alternateListKey] : null);
    if (candidate is List) {
      rawList = candidate;
    }
    meta = container['meta'] is Map
        ? Map<String, dynamic>.from(container['meta'] as Map)
        : (container['pagination'] is Map
            ? Map<String, dynamic>.from(container['pagination'] as Map)
            : (rootMeta ?? container));
  } else if (dataNode is List) {
    rawList = dataNode;
    meta = rootMeta ?? root;
  } else {
    final candidate =
        root['items'] ??
        root['results'] ??
        (alternateListKey != null ? root[alternateListKey] : null);
    if (candidate is List) {
      rawList = candidate;
    }
    meta = rootMeta ?? root;
  }

  if (rawList == null) {
    return null;
  }

  final items = rawList
      .whereType<Map>()
      .map((m) => itemParser(Map<String, dynamic>.from(m)))
      .toList();

  final links = container?['links'] is Map
      ? container!['links'] as Map
      : (root['links'] is Map ? root['links'] as Map : null);

  final currentPage =
      _asInt(meta['current_page'] ?? meta['currentPage'] ?? meta['page']) ??
      requestedPage;
  final perPage =
      _asInt(meta['per_page'] ?? meta['perPage'] ?? meta['limit']) ??
      items.length;
  final total =
      _asInt(meta['total'] ?? meta['total_items'] ?? meta['count']) ??
      items.length;

  final explicitLastPage = _asInt(
    meta['last_page'] ??
        meta['lastPage'] ??
        meta['total_pages'] ??
        meta['totalPages'],
  );
  final nextUrl =
      meta['next_page_url'] ??
      container?['next_page_url'] ??
      root['next_page_url'] ??
      links?['next'];
  final hasNextUrl =
      nextUrl != null &&
      nextUrl.toString().trim().isNotEmpty &&
      nextUrl.toString().trim() != 'null';
  final hasMoreFlag =
      meta['has_more'] == true || meta['has_more_pages'] == true;

  final int lastPage;
  if (explicitLastPage != null && explicitLastPage >= 1) {
    lastPage = explicitLastPage;
  } else if (_asInt(meta['total'] ?? meta['total_items']) != null &&
      perPage > 0) {
    lastPage = math.max(currentPage, (total / perPage).ceil());
  } else if (hasMoreFlag || hasNextUrl) {
    lastPage = currentPage + 1;
  } else {
    lastPage = currentPage;
  }

  return ParsedPage<T>(
    items: items,
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: perPage,
    total: total,
    etag: etag,
  );
}

/// Exception thrown when a paginated catalog tab request fails cleanly.
class TabFetchException implements Exception {
  /// Clean, user-safe error message (never includes endpoint URLs).
  final String message;

  /// Creates a [TabFetchException].
  const TabFetchException(this.message);

  @override
  String toString() => message;
}

/// Default generic user-friendly error message when real technical errors are
/// hidden outside `APP_ENV=development`.
const String defaultSafeUserErrorMessage =
    'Something went wrong. Please try again.';

/// Default connection error message when network/URL details are stripped.
const String defaultConnectionErrorMessage =
    'Could not connect to server. Please check your internet connection and try again.';

bool _isConnectionOrInternalUrlError(String text) {
  final lower = text.toLowerCase();
  return RegExp(r'https?://', caseSensitive: false).hasMatch(text) ||
      lower.contains('endpoint') ||
      lower.contains('dns') ||
      lower.contains('socketexception') ||
      lower.contains('clientexception') ||
      lower.contains('connection refused') ||
      lower.contains('failed host lookup') ||
      lower.contains('connection timed out') ||
      lower.contains('connection reset by peer') ||
      lower.contains('network is unreachable') ||
      lower.contains('handshakeexception');
}

bool _isTechnicalErrorText(String text) {
  if (_isConnectionOrInternalUrlError(text)) {
    return true;
  }
  final lower = text.toLowerCase();
  return lower.contains('authapiexception') ||
      lower.contains('apiexception') ||
      lower.contains('dioexception') ||
      lower.contains('formatexception') ||
      lower.contains('typeerror') ||
      lower.contains('rangeerror') ||
      lower.contains('stateerror') ||
      lower.contains('nosuchmethoderror') ||
      lower.contains('assertionerror') ||
      lower.contains('platformexception') ||
      lower.contains('missingpluginexception') ||
      lower.contains('timeoutexception') ||
      lower.contains('filesystemexception') ||
      lower.contains('pathaccessexception') ||
      lower.contains('unhandled exception') ||
      lower.contains('null check operator') ||
      lower.contains('is not a subtype of') ||
      lower.contains('method is not supported') ||
      lower.contains('supported methods:') ||
      lower.contains('method not allowed') ||
      lower.contains('server returned status') ||
      lower.contains('request failed (') ||
      lower.contains('sqlstate') ||
      lower.contains('pdoexception') ||
      lower.contains('queryexception') ||
      lower.contains('call to undefined') ||
      lower.contains('undefined array key') ||
      lower.contains('undefined property') ||
      lower.contains('attempt to read property') ||
      lower.contains('stack trace') ||
      lower.contains('stacktrace') ||
      lower.contains('vendor/laravel') ||
      lower.contains('app/http/') ||
      lower.contains('.php') ||
      lower.contains('.dart:') ||
      lower.contains('package:') ||
      lower.contains('errno =') ||
      lower.contains('os error:') ||
      (RegExp(r'\b(404|405|500|502|503|504)\b').hasMatch(lower) &&
          (lower.contains('error') ||
              lower.contains('status') ||
              lower.contains('not allowed') ||
              lower.contains('exception') ||
              lower.contains('failed') ||
              lower.contains('route')));
}

/// Sanitizes an error string for user-facing display by removing URLs,
/// endpoint paths, and internal configuration/DNS phrasing, and hiding raw
/// technical/exception errors unless `ApiConfig.isDevelopment` is `true`.
String sanitizeUserErrorMessage(
  String? raw, {
  String fallback = defaultConnectionErrorMessage,
}) {
  var text = (raw ?? '').trim();
  if (text.isEmpty) {
    return fallback;
  }
  if (text.startsWith('Exception:')) {
    text = text.substring('Exception:'.length).trim();
  }
  if (text.isEmpty) {
    return fallback;
  }
  if (ApiConfig.isDevelopment) {
    if (_isConnectionOrInternalUrlError(text)) {
      return fallback;
    }
    return text;
  }
  if (_isTechnicalErrorText(text) ||
      text.startsWith('AuthApiException:') ||
      text.startsWith('Error:') ||
      text.startsWith('FormatException:') ||
      text.startsWith('TypeError:') ||
      text.startsWith('StateError:')) {
    return fallback;
  }
  return text;
}

/// Formats a caught [error] object safely for user-facing display, respecting
/// [ApiConfig.isDevelopment].
String formatUserError(
  Object error, {
  String fallback = defaultSafeUserErrorMessage,
  String? devPrefix,
}) {
  final raw = error is AuthApiException ? error.message : error.toString();
  if (ApiConfig.isDevelopment) {
    final prefix = devPrefix?.trim() ?? '';
    return prefix.isNotEmpty ? '$prefix: $error' : raw;
  }
  return sanitizeUserErrorMessage(raw, fallback: fallback);
}

Map<String, String>? _conditionalHeaders(int page, String? ifNoneMatch) {
  if (page == 1 && ifNoneMatch != null && ifNoneMatch.trim().isNotEmpty) {
    return {'If-None-Match': ifNoneMatch.trim()};
  }
  return null;
}

/// Fetches a page of customer products from `/v1/customer/products`.
Future<ParsedPage<Product>?> fetchProductsPage(
  int page, {
  String? ifNoneMatch,
}) async {
  final res = await ApiService.instance.get(
    '/v1/customer/products',
    query: {'page': page},
    headers: _conditionalHeaders(page, ifNoneMatch),
  );
  if (res.statusCode == 304) {
    return ParsedPage.notModified(etag: res.etag);
  }
  if (!res.isSuccess || res.data == null) {
    throw TabFetchException(sanitizeUserErrorMessage(res.message));
  }
  return parsePaginatedPayload<Product>(
    res.data,
    requestedPage: page,
    alternateListKey: 'products',
    itemParser: Product.fromServerJson,
    etag: res.etag,
  );
}

/// Fetches a page of categories from `/v1/customer/categories` with page-1
/// fallback to `/v1/customer/home`.
Future<ParsedPage<CategoryItem>?> fetchCategoriesPage(
  int page, {
  String? ifNoneMatch,
  void Function(List<Map<String, dynamic>> banners)? onHomeBanners,
}) async {
  final res = await ApiService.instance.get(
    '/v1/customer/categories',
    query: {'page': page},
    headers: _conditionalHeaders(page, ifNoneMatch),
  );
  if (res.statusCode == 304) {
    return ParsedPage.notModified(etag: res.etag);
  }
  if (res.isSuccess && res.data != null) {
    return parsePaginatedPayload<CategoryItem>(
      res.data,
      requestedPage: page,
      alternateListKey: 'categories',
      itemParser: CategoryItem.fromServerJson,
      etag: res.etag,
    );
  }

  if (page == 1 && (res.statusCode == 404 || res.statusCode == 405)) {
    final homeRes = await ApiService.instance.get(
      '/v1/customer/home',
      headers: _conditionalHeaders(page, ifNoneMatch),
    );
    if (homeRes.statusCode == 304) {
      return ParsedPage.notModified(etag: homeRes.etag);
    }
    if (homeRes.isSuccess && homeRes.data is Map) {
      final data = homeRes.data['data'] as Map<String, dynamic>? ?? {};
      if (data['banners'] is List) {
        onHomeBanners?.call(
          (data['banners'] as List).whereType<Map<String, dynamic>>().toList(),
        );
      }
      if (data['categories'] is List) {
        final cats = (data['categories'] as List)
            .whereType<Map>()
            .map((m) => CategoryItem.fromServerJson(Map<String, dynamic>.from(m)))
            .toList();
        return ParsedPage<CategoryItem>(
          items: cats,
          currentPage: 1,
          lastPage: 1,
          perPage: cats.length,
          total: cats.length,
          etag: homeRes.etag,
        );
      }
    }
    if (!homeRes.isSuccess) {
      throw TabFetchException(sanitizeUserErrorMessage(homeRes.message));
    }
  }
  if (!res.isSuccess) {
    throw TabFetchException(sanitizeUserErrorMessage(res.message));
  }
  return null;
}

/// Fetches a page of verified businesses from `/v1/customer/businesses`.
Future<ParsedPage<BusinessItem>?> fetchBusinessesPage(
  int page, {
  String? ifNoneMatch,
}) async {
  final res = await ApiService.instance.get(
    '/v1/customer/businesses',
    query: {'page': page},
    headers: _conditionalHeaders(page, ifNoneMatch),
  );
  if (res.statusCode == 304) {
    return ParsedPage.notModified(etag: res.etag);
  }
  if (!res.isSuccess || res.data == null) {
    throw TabFetchException(sanitizeUserErrorMessage(res.message));
  }
  return parsePaginatedPayload<BusinessItem>(
    res.data,
    requestedPage: page,
    alternateListKey: 'businesses',
    itemParser: BusinessItem.fromServerJson,
    etag: res.etag,
  );
}

/// Fetches a page of official brands from `/v1/customer/brands`.
Future<ParsedPage<BrandItem>?> fetchBrandsPage(
  int page, {
  String? ifNoneMatch,
}) async {
  final res = await ApiService.instance.get(
    '/v1/customer/brands',
    query: {'page': page},
    headers: _conditionalHeaders(page, ifNoneMatch),
  );
  if (res.statusCode == 304) {
    return ParsedPage.notModified(etag: res.etag);
  }
  if (!res.isSuccess || res.data == null) {
    throw TabFetchException(sanitizeUserErrorMessage(res.message));
  }
  return parsePaginatedPayload<BrandItem>(
    res.data,
    requestedPage: page,
    alternateListKey: 'brands',
    itemParser: BrandItem.fromServerJson,
    etag: res.etag,
  );
}
