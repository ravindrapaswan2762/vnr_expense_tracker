import 'dart:async';

import '../../../../core/constants/app_constants.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource local;

  const AuthRepositoryImpl({required this.local});

  @override
  Future<bool> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(
      const Duration(milliseconds: AppConstants.authDelayMs),
    );

    // Mock validation — any email/password accepted for demo
    if (email.isEmpty || password.isEmpty) return false;

    await local.saveToken(AppConstants.mockToken);
    return true;
  }

  @override
  Future<void> logout() async {
    await local.clearToken();
  }

  @override
  Future<bool> isLoggedIn() async {
    return local.hasToken();
  }

  @override
  Future<String?> getToken() async {
    return local.getToken();
  }
}
