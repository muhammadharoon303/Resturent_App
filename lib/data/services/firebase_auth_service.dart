import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class FirebaseAuthService {
  static final FirebaseAuthService _instance = FirebaseAuthService._internal();
  factory FirebaseAuthService() => _instance;
  FirebaseAuthService._internal();

  String? loggedInUserEmail;
  String? loggedInUserName;

  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  User? get currentUser => _auth?.currentUser;
  Stream<User?>? get authStateChanges => _auth?.authStateChanges();

  Future<String?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      loggedInUserEmail = googleUser.email;
      loggedInUserName = googleUser.displayName ?? googleUser.email.split('@').first;
      return googleUser.email;
    } catch (e) {
      debugPrint('Google Sign-In Notice: $e');
    }
    return null;
  }

  Future<UserCredential?> signInAnonymously() async {
    try {
      if (_auth == null) return null;
      return await _auth!.signInAnonymously();
    } catch (e) {
      debugPrint('FirebaseAuth Notice: $e');
      return null;
    }
  }

  Future<UserCredential?> registerWithEmail(String email, String password) async {
    try {
      if (_auth == null) return null;
      return await _auth!.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint('FirebaseAuth Register Error: $e');
      rethrow;
    }
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      if (_auth == null) return null;
      return await _auth!.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint('FirebaseAuth SignIn Error: $e');
      rethrow;
    }
  }

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    return signInWithEmail(email, password);
  }

  Future<UserCredential?> signUpWithEmailAndPassword(String email, String password) async {
    return registerWithEmail(email, password);
  }

  Future<void> signOut() async {
    try {
      await _auth?.signOut();
    } catch (e) {
      debugPrint('FirebaseAuth SignOut Notice: $e');
    }
  }
}
