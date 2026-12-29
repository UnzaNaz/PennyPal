import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// All direct Firebase Auth + Firestore-user calls live here.
/// Screens never talk to Firebase directly — they go through AuthProvider,
/// which goes through this service. Keeps things testable and organized.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel> registerStudent({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user!.uid;
    final newUser = UserModel(
      userId: uid,
      fullName: fullName.trim(),
      email: email.trim(),
      mobileNumber: mobileNumber.trim(),
      role: 'student',
      createdAt: DateTime.now(),
    );

    await _firestore.collection('Users').doc(uid).set(newUser.toMap());
    return newUser;
  }

  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserModel?> fetchUserProfile(String uid) async {
    final doc = await _firestore.collection('Users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Converts raw FirebaseAuthException codes into messages a student
  /// (not a developer) can understand.
  String friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }
}
