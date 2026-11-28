import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';

class AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  final SharedPreferences prefs;

  const AuthLocalDataSource({
    required this.secureStorage,
    required this.prefs,
  });

  Future<void> saveToken(String token) async {
    await secureStorage.write(key: AppConstants.authTokenKey, value: token);
  }

  Future<String?> getToken() async {
    return secureStorage.read(key: AppConstants.authTokenKey);
  }

  Future<void> clearToken() async {
    await secureStorage.delete(key: AppConstants.authTokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  double getTotalBudget() {
    return prefs.getDouble(AppConstants.totalBudgetKey) ??
        AppConstants.defaultBudget;
  }

  Future<void> saveTotalBudget(double amount) async {
    await prefs.setDouble(AppConstants.totalBudgetKey, amount);
  }
}
