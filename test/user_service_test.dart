import 'package:flutter_test/flutter_test.dart';

import 'package:movie_watchlist/models/user_profile.dart';
import 'package:movie_watchlist/services/user_service.dart';

void main() {
  test('username lookup rejects a profile with a different username', () {
    final profile = UserProfile(
      uid: 'uid-1',
      email: '',
      username: 'tester11',
      displayName: 'Tester Eleven',
    );

    expect(UserService.usernameMatchesProfile('tester1', profile), isFalse);
    expect(UserService.usernameMatchesProfile('tester11', profile), isTrue);
    expect(UserService.usernameMatchesProfile('@TESTER11', profile), isTrue);
  });

  group('suggestedUsernameRoot', () {
    test('keeps short usernames instead of truncating past their length', () {
      expect(UserService.suggestedUsernameRoot('abc@example.com'), 'abc');
      expect(UserService.suggestedUsernameRoot('jand05@example.com'), 'jand05');
    });

    test('truncates usernames longer than 20 characters', () {
      const root = 'abcdefghijklmnopqrst';

      expect(UserService.suggestedUsernameRoot('$root@example.com'), root);
      expect(
        UserService.suggestedUsernameRoot('${root}z@example.com'),
        root,
      );
    });

    test('falls back to movie for missing or unusable local parts', () {
      expect(UserService.suggestedUsernameRoot(null), 'movie');
      expect(UserService.suggestedUsernameRoot(''), 'movie');
      expect(UserService.suggestedUsernameRoot('!!@example.com'), 'movie');
      expect(UserService.suggestedUsernameRoot('ab@example.com'), 'movie');
    });
  });

  group('username validation', () {
    test('accepts valid 3, 6, and 20 character usernames', () {
      expect(UserService.isValidUsername('abc'), isTrue);
      expect(UserService.isValidUsername('jand05'), isTrue);
      expect(UserService.isValidUsername('abcdefghijklmnopqrst'), isTrue);
    });

    test('rejects empty, too short, too long, and invalid usernames', () {
      expect(UserService.isValidUsername(''), isFalse);
      expect(UserService.isValidUsername('ab'), isFalse);
      expect(UserService.isValidUsername('abcdefghijklmnopqrstu'), isFalse);
      expect(UserService.isValidUsername('bad name'), isFalse);
    });
  });

  group('nextUsernameCandidate', () {
    test('keeps short roots and appends suffixes within 20 characters', () {
      expect(UserService.nextUsernameCandidate('abc', 1), 'abc1');
      expect(UserService.nextUsernameCandidate('jand05', 12), 'jand0512');
    });

    test('truncates the root so the suffix still fits within 20 characters', () {
      const root = 'abcdefghijklmnopqrst';

      expect(
        UserService.nextUsernameCandidate(root, 1),
        'abcdefghijklmnopqrs1',
      );

      final candidate = UserService.nextUsernameCandidate(root, 99);
      expect(candidate.length, 20);
      expect(candidate.endsWith('99'), isTrue);
    });
  });
}
