import '../../domain/entities/auth_token.dart';

class AuthResponseModel extends AuthToken {
  AuthResponseModel({required super.access, super.refresh});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    dynamic access = json['access'];
    dynamic refresh = json['refresh'];
    dynamic token = json['token'];

    final dynamic data = json['data'];
    if (data is Map<String, dynamic>) {
      access ??= data['access'];
      refresh ??= data['refresh'];
      token ??= data['token'];
    }

    if (token is String) {
      access ??= token;
    } else if (token is Map) {
      access ??= token['access'];
      refresh ??= token['refresh'];
    }

    final accessStr = access is String ? access : (access?.toString() ?? '');
    final String? refreshStr = refresh is String
        ? refresh
        : (refresh is Map || refresh is List ? null : refresh?.toString());

    return AuthResponseModel(access: accessStr, refresh: refreshStr);
  }
}

