/// Barrel file — public API for feature_auth.
///
/// From the talk (Slide 36):
///   "Four export statements. That's it. Four things the rest of the app can see.
///    Everything else lives under src/ and is private by default."
library feature_auth;

export 'src/presentation/login_page.dart';
export 'src/presentation/register_page.dart';
export 'src/domain/auth_repository.dart';
// NOTE: auth_token_dto.dart is NOT exported.
// It lives under src/ and is private by Dart package rules.
