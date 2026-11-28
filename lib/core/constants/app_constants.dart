class AppConstants {
  AppConstants._();

  // Auth
  static const String authTokenKey = 'auth_token';
  static const String mockToken = 'mock_vnr_auth_token_2024';
  static const String testEmail = 'test@vnr.com';
  static const String testPassword = 'password123';
  static const int authDelayMs = 1500;

  // Budget
  static const String totalBudgetKey = 'total_budget';
  static const double defaultBudget = 50000.0;

  // API
  static const String jsonPlaceholderBase = 'https://jsonplaceholder.typicode.com';
  static const String seededKey = 'is_seeded';

  // UX
  static const int searchDebounceMs = 400;
  static const int syncDelayMs = 2000;
}
