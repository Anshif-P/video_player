import '../../../../common/usecase/usecase.dart';
import '../entities/auth_token.dart';
import '../repository/auth_repository.dart';

class LoginParams {
  final String countryCode;
  final String phone;
  const LoginParams({required this.countryCode, required this.phone});
}

class LoginUseCase implements UseCase<Future<AuthToken>, LoginParams> {
  final AuthRepository repository;
  const LoginUseCase(this.repository);

  @override
  Future<AuthToken> call(LoginParams params) {
    return repository.login(
      countryCode: params.countryCode,
      phone: params.phone,
    );
  }
}

