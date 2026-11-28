part of '../app_data_manager.dart';

/// Independent, paginated state container for a single Home tab feed.
class PaginatedTabState<T> extends ChangeNotifier {
  /// Selector extracting a unique string ID from an item.
  final String Function(T item) idSelector;

  /// Optional signature selector used to detect unchanged refresh payloads.
  final String Function(T item)? signatureSelector;

  /// Creates a [PaginatedTabState].
  PaginatedTabState({required this.idSelector, this.signatureSelector});

  List<T> _items = [];
  int _currentPage = 0;
  int _lastPage = 1;
  int _perPage = 0;
  int _total = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasAttemptedSync = false;
  String? _error;
  DateTime? _lastSyncTime;
  int _generation = 0;
  Future<bool>? _inFlightRefresh;
  Future<bool>? _inFlightLoadMore;

  /// Unmodifiable list of items currently loaded for this tab.
  List<T> get items => UnmodifiableListView(_items);

  /// Highest loaded 1-based page number (`0` before initial sync).
  int get currentPage => _currentPage;

  /// Total pages reported by the backend (`1` by default).
  int get lastPage => _lastPage;

  /// Page size reported by the backend.
  int get perPage => _perPage;

  /// Total count of matching items on the backend.
  int get total => _total;

  /// Whether page-1 refresh is currently in flight.
  bool get isLoading => _isLoading;

  /// Whether loading the next page is currently in flight.
  bool get isLoadingMore => _isLoadingMore;

  /// Whether at least one network sync attempt completed for this tab.
  bool get hasAttemptedSync => _hasAttemptedSync;

  /// Last network/sync error message, if any.
  String? get error => _error;

  /// Timestamp of the last successful sync for this tab.
  DateTime? get lastSyncTime => _lastSyncTime;

  /// `true` only when page 1+ has synced and more pages remain on the server.
  bool get hasMore =>
      _hasAttemptedSync && _currentPage > 0 && _currentPage < _lastPage;

  void _setCachedItems(List<T> items) {
    _items = List<T>.from(items);
    notifyListeners();
  }

  void _setTestItems(List<T> items) {
    _generation++;
    _inFlightRefresh = null;
    _inFlightLoadMore = null;
    _items = List<T>.from(items);
    _currentPage = 1;
    _lastPage = 1;
    _perPage = items.length;
    _total = items.length;
    _isLoading = false;
    _isLoadingMore = false;
    _hasAttemptedSync = true;
    _error = null;
    notifyListeners();
  }

  void _reset() {
    _generation++;
    _inFlightRefresh = null;
    _inFlightLoadMore = null;
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    _perPage = 0;
    _total = 0;
    _isLoading = false;
    _isLoadingMore = false;
    _hasAttemptedSync = false;
    _error = null;
    _lastSyncTime = null;
    notifyListeners();
  }

  void _notify() => notifyListeners();
}
