import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/firebase_service.dart';

/// Holds the signed-in user for the demo "role selection" login.
///
/// This is deliberately not Firebase Auth — the spec calls for a simple
/// role selection on login, so we persist the chosen profile to the
/// `users` collection instead.
class AuthProvider extends ChangeNotifier {
  AuthProvider({FirebaseService? service})
      : _service = service ?? FirebaseService.instance;

  final FirebaseService _service;

  AppUser? _user;
  bool _busy = false;

  AppUser? get user => _user;
  bool get busy => _busy;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Signs the user in by upserting their profile in Firestore.
  /// Returns null on success, or an error message on failure.
  Future<String?> signIn({
    required String name,
    required String email,
    required String role,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final user = AppUser(
        id: normalizedEmail,
        name: name.trim(),
        email: normalizedEmail,
        role: role,
      );
      await _service.saveUser(user);
      _user = user;
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
