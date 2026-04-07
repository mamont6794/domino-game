import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user.dart';
import 'firebase_service.dart';

/// Handles Firebase Authentication operations.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseService _firebaseService = FirebaseService();

  /// Returns the current authenticated user.
  User? get currentUser => _auth.currentUser;

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password.
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Create a new account with email and password.
  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.updateDisplayName(displayName);

    final appUser = AppUser(
      uid: credential.user!.uid,
      displayName: displayName,
      email: email,
      photoUrl: credential.user?.photoURL,
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );

    await _firebaseService.createUserProfile(appUser);
    return appUser;
  }

  /// Sign in with Google.
  Future<AppUser?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user!;

    // Check if user profile exists, create if not
    AppUser? appUser = await _firebaseService.getUserProfile(user.uid);
    if (appUser == null) {
      appUser = AppUser(
        uid: user.uid,
        displayName: user.displayName ?? 'Player',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
      );
      await _firebaseService.createUserProfile(appUser);
    }

    return appUser;
  }

  /// Send password reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Sign out.
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  /// Update user display name.
  Future<void> updateDisplayName(String displayName) async {
    await _auth.currentUser?.updateDisplayName(displayName);
  }

  /// Delete the current user account.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firebaseService.deleteUserProfile(user.uid);
      await user.delete();
    }
  }
}
