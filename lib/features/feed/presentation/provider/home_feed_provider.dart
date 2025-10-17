import 'package:flutter/foundation.dart';

import '../../domain/entities/feed.dart';
import '../../domain/usecases/get_home_feeds.dart';

class HomeFeedProvider extends ChangeNotifier {
  HomeFeedProvider(this._getHome, {this.token});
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
      _feeds = await _getHome(GetHomeFeedsParams(token: token));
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
}
