import '../entities/auth_token.dart';

abstract class AuthRepository {
  Future<AuthToken> login({required String countryCode, required String phone});
}
