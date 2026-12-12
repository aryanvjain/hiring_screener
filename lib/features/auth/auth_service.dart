import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/app_user.dart';

/// All sign up, log in and log out code lives here, so screens never talk to
/// Firebase Auth directly. Two things are involved:
///   1. Firebase Auth: stores the email and password and gives each person a uid.
///   2. Firestore `users/{uid}`: stores our own data (name, accountType).
class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  /// Creates the login, then the `users/{uid}` document. Returns the new user.
  static Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required AccountType accountType,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = AppUser(
      id: cred.user!.uid,
      name: name,
      email: email,
      accountType: accountType,
    );
    try {
      await _db.collection('users').doc(user.id).set({
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Don't leave a login that has no profile behind.
      await cred.user!.delete();
      rethrow;
    }
    return user;
  }

  /// Checks the password, then reads `users/{uid}` to find out if this person
  /// is a company or a candidate.
  static Future<AppUser> logIn({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await _db.collection('users').doc(cred.user!.uid).get();
    if (!doc.exists) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'profile-missing');
    }
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  static Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  static Future<void> signOut() => _auth.signOut();
}
