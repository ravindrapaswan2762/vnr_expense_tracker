import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:vnr_project/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:vnr_project/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late MockAuthLocalDataSource mockLocal;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockLocal = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(local: mockLocal);
  });

  group('AuthRepository.login', () {
    test('returns true and stores token on valid credentials', () async {
      when(() => mockLocal.saveToken(any())).thenAnswer((_) async {});

      final result = await repository.login('user@test.com', 'password123');

      expect(result, isTrue);
      verify(() => mockLocal.saveToken(any())).called(1);
    });

    test('returns false and does not store token on empty email', () async {
      final result = await repository.login('', 'password123');

      expect(result, isFalse);
      verifyNever(() => mockLocal.saveToken(any()));
    });

    test('returns false and does not store token on empty password', () async {
      final result = await repository.login('user@test.com', '');

      expect(result, isFalse);
      verifyNever(() => mockLocal.saveToken(any()));
    });
  });

  group('AuthRepository.isLoggedIn', () {
    test('returns true when local source has token', () async {
      when(() => mockLocal.hasToken()).thenAnswer((_) async => true);

      final result = await repository.isLoggedIn();

      expect(result, isTrue);
    });

    test('returns false when no token stored', () async {
      when(() => mockLocal.hasToken()).thenAnswer((_) async => false);

      final result = await repository.isLoggedIn();

      expect(result, isFalse);
    });
  });

  group('AuthRepository.logout', () {
    test('clears token from local storage on logout', () async {
      when(() => mockLocal.clearToken()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => mockLocal.clearToken()).called(1);
    });
  });
}
