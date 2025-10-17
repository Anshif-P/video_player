class CountryCode {
  final String name;
  final String dialCode;
  final String code;
  const CountryCode(this.name, this.dialCode, this.code);
}

const countries = <CountryCode>[
  CountryCode('India', '+91', 'IN'),
  CountryCode('United States', '+1', 'US'),
  CountryCode('United Kingdom', '+44', 'GB'),
  CountryCode('Canada', '+1', 'CA'),
  CountryCode('Australia', '+61', 'AU'),
  CountryCode('United Arab Emirates', '+971', 'AE'),
  CountryCode('Singapore', '+65', 'SG'),
  CountryCode('Germany', '+49', 'DE'),
  CountryCode('France', '+33', 'FR'),
  CountryCode('Italy', '+39', 'IT'),
  CountryCode('Spain', '+34', 'ES'),
  CountryCode('Brazil', '+55', 'BR'),
  CountryCode('Mexico', '+52', 'MX'),
  CountryCode('Japan', '+81', 'JP'),
  CountryCode('China', '+86', 'CN'),
  CountryCode('Bangladesh', '+880', 'BD'),
  CountryCode('Nepal', '+977', 'NP'),
  CountryCode('Sri Lanka', '+94', 'LK'),
  CountryCode('Pakistan', '+92', 'PK'),
  CountryCode('Saudi Arabia', '+966', 'SA'),
];

