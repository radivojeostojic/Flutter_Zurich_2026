import 'dart:async';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:shared_models/shared_models.dart';
import '../domain/auth_repository.dart';
import 'auth_token_dto.dart';

/// Concrete auth implementation — lives under src/, NOT exported.
/// Uses Firebase Auth under the hood.
/// Also implements AuthStateProvider (from core_auth) for cross-feature consumption.
class ApiAuthRepository implements AuthRepository, AuthStateProvider {
  final ApiClient _apiClient;
  final _stateController = StreamController<AuthState>.broadcast();

  AuthTokenDto? _currentToken;

  ApiAuthRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // --- AuthRepository (feature-internal) ---

  @override
  Future<User> login({required String email, required String password}) async {
    final result = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      body: {'email': email, 'password': password},
      fromJson: (json) => json as Map<String, dynamic>,
    );
    _currentToken = AuthTokenDto.fromJson(result);
    _stateController.add(AuthState.authenticated);
    return User.fromJson(result['user'] as Map<String, dynamic>);
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final result = await _apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      body: {'email': email, 'password': password, 'name': name},
      fromJson: (json) => json as Map<String, dynamic>,
    );
    _currentToken = AuthTokenDto.fromJson(result);
    _stateController.add(AuthState.authenticated);
    return User.fromJson(result['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    _currentToken = null;
    _stateController.add(AuthState.unauthenticated);
  }

  @override
  Future<void> resetPassword({required String email}) async {
    await _apiClient.post(
      '/auth/reset-password',
      body: {'email': email},
      fromJson: (_) => null,
    );
  }

  // --- AuthStateProvider (cross-feature contract) ---

  @override
  Stream<AuthState> get authStateChanges => _stateController.stream;

  @override
  AuthState get currentState =>
      _currentToken != null ? AuthState.authenticated : AuthState.unauthenticated;

  @override
  Future<String> getValidToken() async {
    if (_currentToken == null) {
      throw const UnauthenticatedException();
    }
    if (_currentToken!.isExpired) {
      // Attempt refresh
      try {
        final result = await _apiClient.post<Map<String, dynamic>>(
          '/auth/refresh',
          body: {'refresh_token': _currentToken!.refreshToken},
          fromJson: (json) => json as Map<String, dynamic>,
        );
        _currentToken = AuthTokenDto.fromJson(result);
      } catch (_) {
        _currentToken = null;
        _stateController.add(AuthState.unauthenticated);
        throw const UnauthenticatedException('Token refresh failed');
      }
    }
    return _currentToken!.accessToken;
  }
}
