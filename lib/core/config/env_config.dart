class EnvConfig {
  static const String searchFlow = String.fromEnvironment(
    'SEARCH_FLOW_URL',
    defaultValue: 'https://flightsearch.flytoall.com',
  );

  static const String bookingFlow = String.fromEnvironment(
    'BOOKING_FLOW_URL',
    defaultValue: 'https://flightflow.flytoall.com',
  );

  static const String fareRules = String.fromEnvironment(
    'FARE_RULES_URL',
    defaultValue: 'https://flightprov.flytoall.com',
  );

  static const String prepay = String.fromEnvironment(
    'PREPAY_URL',
    defaultValue: 'https://prepayapi.flytoall.com',
  );

  static const String users = String.fromEnvironment(
    'USERS_URL',
    defaultValue: 'https://Usersapi.flytoall.com',
  );

  static const String admin = String.fromEnvironment(
    'ADMIN_URL',
    defaultValue: 'https://adminapi.flytoall.com',
  );

  static const String backOffice = String.fromEnvironment(
    'BACK_OFFICE_URL',
    defaultValue: 'https://backofficeapi.flytoall.com',
  );
}
