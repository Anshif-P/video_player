import 'package:flutter/foundation.dart';

import '../../data/models/feed.dart';
import '../../data/repositories/feed_repository.dart';

class MyFeedsProvider extends ChangeNotifier {
  MyFeedsProvider(this._repo, {required this.token});
  final FeedRepository _repo;
  final String token;

  final List<FeedModel> _items = [];
  List<FeedModel> get items => List.unmodifiable(_items);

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
      final pageResult = await _repo.fetchMyFeeds(token: token, page: _page);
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
