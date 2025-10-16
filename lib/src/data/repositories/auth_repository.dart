import 'package:http/http.dart' as http;

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../models/auth_response.dart';

class AuthRepository {
  AuthRepository(this._client);

  final ApiClient _client;

  Future<AuthResponse> login({required String countryCode, required String phone}) async {
    final Map<String, String> fields = {
      'country_code': countryCode,
      'phone': phone,
    };
    // Use multipart form-data per brief
    final json = await _client.postMultipartForm(ApiEndpoints.otpVerified, fields: fields);
    return AuthResponse.fromJson(json);
  }
}
