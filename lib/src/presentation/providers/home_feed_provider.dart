import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

import '../../data/models/feed.dart';
import '../../data/repositories/feed_repository.dart';

class HomeFeedProvider extends ChangeNotifier {
  HomeFeedProvider(this._repo, {this.token});
  final FeedRepository _repo;
  final String? token;

  List<FeedModel> _feeds = [];
  List<FeedModel> get feeds => _feeds;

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
      _feeds = await _repo.fetchHomeFeeds(token: token);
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
