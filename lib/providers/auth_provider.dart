import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// Provider managing authentication state.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirebaseService _firebaseService = FirebaseService();

  AuthState _state = AuthState.initial;
  AppUser? _currentUser;
  String? _errorMessage;

  AuthState get state => _state;
  AppUser? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((User? user) async {
      if (user != null) {
        final appUser = await _firebaseService.getUserProfile(user.uid);
        _currentUser = appUser;
        _state = AuthState.authenticated;
        await _firebaseService.updateOnlineStatus(user.uid, isOnline: true);
      } else {
        _currentUser = null;
        _state = AuthState.unauthenticated;
      }
      notifyListeners();
    });
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setState(AuthState.loading);
    try {
      await _authService.signInWithEmail(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      _setState(AuthState.error);
      return false;
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setState(AuthState.loading);
    try {
      final user = await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      _currentUser = user;
      _setState(AuthState.authenticated);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      _setState(AuthState.error);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setState(AuthState.loading);
    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) {
        _setState(AuthState.unauthenticated);
        return false;
      }
      _currentUser = user;
      _setState(AuthState.authenticated);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AuthState.error);
      return false;
    }
  }

  Future<void> signOut() async {
    if (_currentUser != null) {
      await _firebaseService.updateOnlineStatus(
        _currentUser!.uid,
        isOnline: false,
      );
    }
    await _authService.signOut();
    _currentUser = null;
    _setState(AuthState.unauthenticated);
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _setState(AuthState.unauthenticated);
    }
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  String _mapFirebaseError(String code) {
    return switch (code) {
      'user-not-found' => 'Користувача не знайдено',
      'wrong-password' => 'Невірний пароль',
      'email-already-in-use' => 'Email вже використовується',
      'invalid-email' => 'Невірний формат email',
      'weak-password' => 'Пароль занадто слабкий (мін. 6 символів)',
      'network-request-failed' => 'Помилка мережі',
      'too-many-requests' => 'Забагато спроб. Спробуйте пізніше',
      _ => 'Помилка автентифікації: $code',
    };
  }
}
