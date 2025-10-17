import 'package:flutter/foundation.dart';

import '../../../../common/storage/token_storage.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/usecases/login.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._login, this._storage);

  final LoginUseCase _login;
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
      final AuthToken res = await _login(LoginParams(countryCode: countryCode, phone: phone));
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
