class AuthResponse {
  final String access;
  final String? refresh;

  AuthResponse({required this.access, this.refresh});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // The backend may return any of the following shapes:
    // 1) { "access": "...", "refresh": "..." }
    // 2) { "token": "..." }
    // 3) { "token": { "access": "...", "refresh": "..." } }
    // 4) { "data": { "access": "...", "refresh": "..." } }
    // 5) { "data": { "token": { "access": "...", ... } } }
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
    final String? refreshStr = refresh is String ? refresh : (refresh is Map || refresh is List ? null : refresh?.toString());

    return AuthResponse(access: accessStr, refresh: refreshStr);
  }
}
