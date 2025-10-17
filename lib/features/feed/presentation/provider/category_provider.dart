import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:noviindus_machine_task/common/usecase/usecase.dart';

import '../../domain/entities/category.dart' as domain;
import '../../domain/usecases/get_categories.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider(this._getCategories);

  final GetCategoriesUseCase _getCategories;
  List<domain.Category> _items = [];
  List<domain.Category> get items => _items;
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
      _items = await _getCategories(const NoParams());
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      _safeNotify();
    }
  }
}
