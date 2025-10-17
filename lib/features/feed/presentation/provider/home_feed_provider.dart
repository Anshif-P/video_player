import 'package:flutter/foundation.dart';

import '../../domain/entities/feed.dart';
import '../../domain/usecases/get_home_feeds.dart';

class HomeFeedProvider extends ChangeNotifier {
  HomeFeedProvider(this._getHome, {this.token, List<int>? categoryIds})
      : _categoryIds = {...?categoryIds};
  final GetHomeFeedsUseCase _getHome;
  final String? token;

  List<Feed> _feeds = [];
  List<Feed> get feeds => _feeds;

  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;

  int? _playingIndex;
  int? get playingIndex => _playingIndex;

  final Set<int> _categoryIds;
  List<int> get categoryIds => _categoryIds.toList(growable: false)..sort();

  bool _disposed = false;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> fetch() async {
    try {
      _loading = true;
      _error = null;
      _safeNotify();
      _feeds = await _getHome(GetHomeFeedsParams(token: token, categoryIds: _categoryIds.isEmpty ? null : _categoryIds.toList()));
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      _safeNotify();
    }
  }

  void setPlaying(int? index) {
    if (_playingIndex == index) return;
    _playingIndex = index;
    _safeNotify();
  }

  void toggleCategory(int id) {
    if (_categoryIds.contains(id)) {
      _categoryIds.remove(id);
    } else {
      _categoryIds.add(id);
    }
    _playingIndex = null;
    fetch();
  }

  void clearCategories() {
    if (_categoryIds.isEmpty) return;
    _categoryIds.clear();
    _playingIndex = null;
    fetch();
  }
}
