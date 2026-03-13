import 'package:shared_models/shared_models.dart';

/// Abstract auth repository — extracted in the "three PRs" phase.
/// Production: ApiAuthRepository (Firebase).
/// Tests: MockAuthRepository.
abstract class AuthRepository {
  Future<User> login({required String email, required String password});
  Future<User> register({required String email, required String password, required String name});
  Future<void> logout();
  Future<void> resetPassword({required String email});
}
