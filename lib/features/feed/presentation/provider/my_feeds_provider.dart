import 'package:flutter/foundation.dart';

import '../../domain/entities/feed.dart';
import '../../domain/usecases/get_my_feeds.dart';

class MyFeedsProvider extends ChangeNotifier {
  MyFeedsProvider(this._getMyFeeds, {required this.token});
  final GetMyFeedsUseCase _getMyFeeds;
  final String token;

  final List<Feed> _items = [];
  List<Feed> get items => List.unmodifiable(_items);

  bool _loading = false;
  bool get loading => _loading;
  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  int _page = 1;

  String? _error;
  String? get error => _error;

  Future<void> refresh() async {
    _items.clear();
    _page = 1;
    _hasMore = true;
    notifyListeners();
    await fetchMore();
  }

  Future<void> fetchMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    try {
      if (_items.isEmpty) {
        _loading = true;
      } else {
        _loadingMore = true;
      }
      _error = null;
      notifyListeners();
      final pageResult = await _getMyFeeds(GetMyFeedsParams(token: token, page: _page));
      _items.addAll(pageResult.items);
      _hasMore = pageResult.hasMore;
      if (_hasMore) {
        _page = pageResult.nextPage ?? (_page + 1);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      _loadingMore = false;
      notifyListeners();
    }
  }
}
