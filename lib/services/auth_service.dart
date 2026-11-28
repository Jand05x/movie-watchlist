import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'user_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      UserService.clearCache();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Could not sign in. ${e.toString()}';
    }
  }

  static bool shouldDeleteNewlyCreatedAccount({
    required bool hasNewCredential,
    required bool profileCheckSucceeded,
    required bool profileExists,
    required bool signedInUserMatchesCreatedUser,
  }) {
    return hasNewCredential &&
        profileCheckSucceeded &&
        !profileExists &&
        signedInUserMatchesCreatedUser;
  }

  Future<String?> signUp(
    String email,
    String password,
    String username,
  ) async {
    if (!UserService.isValidUsername(username)) {
      return 'Usernames must be 3-20 characters: letters, numbers, or _.';
    }

    final name = UserService.normalize(username);
    UserCredential? credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await UserService.createProfile(username: name);
      UserService.clearCache();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } on StateError catch (e) {
      final message = e.message;
      if (await _recoverFailedSignUp(credential?.user, name)) return null;
      return message;
    } catch (e) {
      final message = 'Could not create your account. ${e.toString()}';
      if (await _recoverFailedSignUp(credential?.user, name)) return null;
      return message;
    }
  }

  Future<bool> _recoverFailedSignUp(User? createdUser, String username) async {
    if (createdUser == null) return false;

    var profileCheckSucceeded = false;
    var profileExists = false;
    try {
      profileExists = await UserService.profileExistsForRecovery(createdUser.uid);
      profileCheckSucceeded = true;
      if (profileExists) {
        final profile = await UserService.fetchProfile(createdUser.uid);
        if (profile != null &&
            UserService.usernameMatchesProfile(username, profile)) {
          UserService.clearCache();
          return true;
        }
      }
    } catch (_) {
      profileCheckSucceeded = false;
    }

    final matchesCurrentUser = _auth.currentUser?.uid == createdUser.uid;
    if (shouldDeleteNewlyCreatedAccount(
      hasNewCredential: true,
      profileCheckSucceeded: profileCheckSucceeded,
      profileExists: profileExists,
      signedInUserMatchesCreatedUser: matchesCurrentUser,
    )) {
      try {
        await createdUser.delete();
      } catch (_) {}
    }

    if (_auth.currentUser?.uid == createdUser.uid) {
      try {
        await _auth.signOut();
      } catch (_) {}
    }
    UserService.clearCache();
    return false;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    UserService.clearCache();
  }
}
