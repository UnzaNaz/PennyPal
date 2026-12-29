import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Exposes auth state + loading/error flags to the UI via Provider.
/// Screens call methods here; they never call AuthService directly.
class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isLoading = false;
  String? errorMessage;
  UserModel? userProfile;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<bool> register({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
  }) async {
    _setLoading(true);
    try {
      userProfile = await _authService.registerStudent(
        fullName: fullName,
        email: email,
        mobileNumber: mobileNumber,
        password: password,
      );
      errorMessage = null;
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _authService.friendlyError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    try {
      await _authService.login(email: email, password: password);
      final uid = _authService.currentUser!.uid;
      final profile = await _authService.fetchUserProfile(uid);

      if (profile != null && profile.isDisabled) {
        // Account has been disabled by an Admin — sign back out
        // immediately rather than letting them into the app.
        await _authService.logout();
        userProfile = null;
        errorMessage = 'This account has been disabled. Contact support for help.';
        return false;
      }

      userProfile = profile;
      errorMessage = null;
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _authService.friendlyError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Fixes a real bug: on a fresh app restart, Firebase's authStateChanges
  /// fires with an already-logged-in user immediately, but userProfile
  /// (including their role) was previously only ever set inside
  /// login()/register() — meaning a restarted app never knew whether the
  /// signed-in user was an Admin or Student. This loads the profile for
  /// the given uid if it isn't already loaded, so role-based routing
  /// works correctly even after a cold start.
  Future<UserModel?> ensureProfileLoaded(String uid) async {
    if (userProfile != null && userProfile!.userId == uid) {
      return userProfile;
    }
    final profile = await _authService.fetchUserProfile(uid);
    userProfile = profile;
    notifyListeners();
    return profile;
  }

  Future<void> logout() async {
    await _authService.logout();
    userProfile = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}
