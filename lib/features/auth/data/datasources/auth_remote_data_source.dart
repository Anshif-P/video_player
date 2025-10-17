import '../../../../common/network/api_client.dart';
import '../../../../common/network/api_endpoints.dart';
import '../models/auth_request_body.dart';
import '../models/auth_response_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<AuthResponseModel> login({required String countryCode, required String phone}) async {
    final body = AuthRequestBody(countryCode: countryCode, phone: phone);
    final json = await _client.postMultipartForm(
      ApiEndpoints.otpVerified,
      fields: body.toJson(),
    );
    return AuthResponseModel.fromJson(json);
  }
}

