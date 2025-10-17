class AuthRequestBody {
  final String countryCode;
  final String phone;

  const AuthRequestBody({required this.countryCode, required this.phone});

  Map<String, String> toJson() => {
        'country_code': countryCode,
        'phone': phone,
      };
}

