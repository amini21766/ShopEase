import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart' as app_models;
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  app_models.User? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isGuest = false;

  app_models.User? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isGuest => _isGuest;
  bool get isAuthenticated => _isLoggedIn && !_isGuest;
  bool get isSeller => _user?.isSeller ?? false;
  bool get isBuyer => _user?.isBuyer ?? false;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    firebase_auth.FirebaseAuth.instance.authStateChanges().listen((firebase_auth.User? firebaseUser) async {
      if (firebaseUser != null) {
        _isLoggedIn = true;
        _isGuest = false;
        // Fetch user data from Firestore
        final userData = await UserService.getUserProfile(firebaseUser.uid);
        if (userData != null) {
          _user = userData;
        } else {
          // Create default user profile
          _user = app_models.User(
            id: firebaseUser.uid,
            name: firebaseUser.displayName ?? 'User',
            email: firebaseUser.email ?? '',
            profileImage: firebaseUser.photoURL,
            createdAt: DateTime.now(),
            role: 'buyer',
          );
          await UserService.saveUserProfile(_user!);
        }
      } else {
        // Check if guest mode is active
        final prefs = await SharedPreferences.getInstance();
        final isGuest = prefs.getBool('is_guest') ?? false;

        if (isGuest) {
          // Restore guest user
          final guestId = prefs.getString('guest_id') ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
          final guestName = prefs.getString('guest_name') ?? 'Guest User';

          _user = app_models.User(
            id: guestId,
            name: guestName,
            email: 'guest@shopease.com',
            isGuest: true,
            createdAt: DateTime.now(),
            role: 'buyer',
          );
          _isLoggedIn = true;
          _isGuest = true;
        } else {
          _isLoggedIn = false;
          _isGuest = false;
          _user = null;
        }
      }
      notifyListeners();
    });
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userEmail = prefs.getString('user_email');
    final userName = prefs.getString('user_name');
    final isGuest = prefs.getBool('is_guest') ?? false;

    if (isGuest) {
      // Restore guest session
      _user = app_models.User(
        id: prefs.getString('guest_id') ?? 'guest_${DateTime.now().millisecondsSinceEpoch}',
        name: prefs.getString('guest_name') ?? 'Guest User',
        email: 'guest@shopease.com',
        isGuest: true,
        createdAt: DateTime.now(),
        role: 'buyer',
      );
      _isLoggedIn = true;
      _isGuest = true;
    } else if (userEmail != null && userName != null) {
      _user = app_models.User(
        id: prefs.getString('user_id') ?? '',
        name: userName,
        email: userEmail,
        role: prefs.getString('user_role') ?? 'buyer',
      );
      _isLoggedIn = true;
      _isGuest = false;
    }
    notifyListeners();
  }

  // Login as Guest
  Future<void> loginAsGuest() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create guest user
      final guestId = 'guest_${DateTime.now().millisecondsSinceEpoch}';
      final guestUser = app_models.User(
        id: guestId,
        name: 'Guest User',
        email: 'guest@shopease.com',
        isGuest: true,
        createdAt: DateTime.now(),
        role: 'buyer',
      );

      // Save guest session to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_guest', true);
      await prefs.setString('guest_id', guestId);
      await prefs.setString('guest_name', 'Guest User');

      _user = guestUser;
      _isLoggedIn = true;
      _isGuest = true;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to continue as guest';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await firebase_auth.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Clear guest mode
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('is_guest');
      await prefs.remove('guest_id');
      await prefs.remove('guest_name');

      // Fetch user data from Firestore
      final userData = await UserService.getUserProfile(credential.user!.uid);
      _user = userData ?? app_models.User(
        id: credential.user!.uid,
        name: credential.user!.displayName ?? 'User',
        email: credential.user!.email ?? email,
        role: 'buyer',
      );

      // Save user data
      await prefs.setString('user_id', credential.user!.uid);
      await prefs.setString('user_name', _user!.name);
      await prefs.setString('user_email', _user!.email);
      await prefs.setString('user_role', _user!.role);

      _isLoggedIn = true;
      _isGuest = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _getErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String role = 'buyer',
    String? shopName,
    String? shopDescription,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await firebase_auth.FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 30));

      // Update display name
      await credential.user?.updateDisplayName(name);

      // Clear guest mode
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('is_guest');
      await prefs.remove('guest_id');
      await prefs.remove('guest_name');

      // Save user data
      await prefs.setString('user_id', credential.user!.uid);
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);
      await prefs.setString('user_role', role);

      // Create user profile in Firestore
      final newUser = app_models.User(
        id: credential.user!.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
        role: role,
        shopName: shopName,
        shopDescription: shopDescription,
      );

      try {
        await UserService.saveUserProfile(newUser).timeout(const Duration(seconds: 10));
      } catch (e) {
        print('Error saving user to Firestore: $e');
        // Continue even if Firestore save fails
      }

      _user = newUser;
      _isLoggedIn = true;
      _isGuest = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = _getErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      // Clear all session data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('is_guest');
      await prefs.remove('guest_id');
      await prefs.remove('guest_name');
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_role');

      if (!_isGuest) {
        // Sign out from Firebase if not guest
        await firebase_auth.FirebaseAuth.instance.signOut();
      }

      _user = null;
      _isLoggedIn = false;
      _isGuest = false;
      notifyListeners();
    } catch (e) {
      print('Error logging out: $e');
    }
  }

  Future<void> updateUser(app_models.User updatedUser) async {
    _user = updatedUser;
    notifyListeners();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Invalid password';
      case 'email-already-in-use':
        return 'Email is already registered';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'network-request-failed':
        return 'Network error. Please try again';
      default:
        return 'Authentication failed';
    }
  }
}