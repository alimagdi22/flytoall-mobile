import '../config/env_config.dart';

class Environment {
  static String get searchFlow => EnvConfig.searchFlow;
  static String get bookingFlow => EnvConfig.bookingFlow;
  static String get fareRules => EnvConfig.fareRules;
  static String get prepay => EnvConfig.prepay;
  static String get users => EnvConfig.users;
  static String get admin => EnvConfig.admin;
  static String get backOffice => EnvConfig.backOffice;
}
