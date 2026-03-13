import 'constants.dart';

// All API endpoints in one place — no versioning, no per-feature grouping.
class ApiConfig {
  static String get products => '$apiBaseUrl/products';
  static String get login => '$apiBaseUrl/auth/login';
  static String get register => '$apiBaseUrl/auth/register';
  static String get orders => '$apiBaseUrl/orders';
  static String get profile => '$apiBaseUrl/users/me';
  static String get checkout => '$apiBaseUrl/checkout';

  // Auth token stored as a plain static string. Any file can read/write it.
  static String? authToken;
}
