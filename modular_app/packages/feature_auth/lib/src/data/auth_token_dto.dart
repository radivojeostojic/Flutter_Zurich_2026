/// Internal DTO — NOT exported via the barrel file.
///
/// From the talk (Slide 30):
///   "A junior developer submitted a PR with:
///    import 'package:feature_auth/src/data/models/auth_token_dto.dart'
///    ...The only thing stopping this was a comment in a code review."
///
/// With packages, the Dart analyzer blocks this import with:
///   "Don't import implementation files from another package."
class AuthTokenDto {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  const AuthTokenDto({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory AuthTokenDto.fromJson(Map<String, dynamic> json) => AuthTokenDto(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
        expiresAt: DateTime.parse(json['expires_at'] as String),
      );
}
