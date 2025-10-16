import 'package:flutter/foundation.dart';

import '../../data/models/category.dart';
import '../../data/repositories/feed_repository.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider(this._repo);

  final FeedRepository _repo;
  List<CategoryModel> _items = [];
  List<CategoryModel> get items => _items;
  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;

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
      _items = await _repo.fetchCategories();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      _safeNotify();
    }
  }
}
