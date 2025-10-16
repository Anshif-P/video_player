import 'package:flutter/foundation.dart';

import '../../core/storage/token_storage.dart';
import '../../data/models/auth_response.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo, this._storage);

  final AuthRepository _repo;
  final TokenStorage _storage;

  String? _token;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;

  Future<void> loadToken() async {
    _token = await _storage.read();
    notifyListeners();
  }

  Future<bool> login({required String countryCode, required String phone}) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();
      final AuthResponse res = await _repo.login(countryCode: countryCode, phone: phone);
      _token = res.access;
      await _storage.save(_token!);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    await _storage.clear();
    notifyListeners();
  }
}

