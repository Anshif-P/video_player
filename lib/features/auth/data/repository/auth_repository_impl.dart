import '../datasources/auth_remote_data_source.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<AuthToken> login({required String countryCode, required String phone}) async {
    return _remote.login(countryCode: countryCode, phone: phone);
  }
}
