import 'package:flutter_test/flutter_test.dart';

import 'package:movie_watchlist/services/auth_service.dart';

void main() {
  group('shouldDeleteNewlyCreatedAccount', () {
    test('deletes only a confirmed new account with no profile', () {
      expect(
        AuthService.shouldDeleteNewlyCreatedAccount(
          hasNewCredential: true,
          profileCheckSucceeded: true,
          profileExists: false,
          signedInUserMatchesCreatedUser: true,
        ),
        isTrue,
      );
    });

    test('does not delete when the profile already exists', () {
      expect(
        AuthService.shouldDeleteNewlyCreatedAccount(
          hasNewCredential: true,
          profileCheckSucceeded: true,
          profileExists: true,
          signedInUserMatchesCreatedUser: true,
        ),
        isFalse,
      );
    });

    test('does not delete when profile existence could not be verified', () {
      expect(
        AuthService.shouldDeleteNewlyCreatedAccount(
          hasNewCredential: true,
          profileCheckSucceeded: false,
          profileExists: false,
          signedInUserMatchesCreatedUser: true,
        ),
        isFalse,
      );
    });

    test('does not delete when the current user is a different account', () {
      expect(
        AuthService.shouldDeleteNewlyCreatedAccount(
          hasNewCredential: true,
          profileCheckSucceeded: true,
          profileExists: false,
          signedInUserMatchesCreatedUser: false,
        ),
        isFalse,
      );
    });

    test('does not delete without a newly created credential', () {
      expect(
        AuthService.shouldDeleteNewlyCreatedAccount(
          hasNewCredential: false,
          profileCheckSucceeded: true,
          profileExists: false,
          signedInUserMatchesCreatedUser: true,
        ),
        isFalse,
      );
    });
  });
}
