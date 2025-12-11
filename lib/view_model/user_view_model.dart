import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:car_fixer/all.dart';

class UserViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // State
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _currentUser;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;

  /// Initialize user from SharedPreferences (fast), then refresh from Firestore if logged in
  Future<void> initUser() async {
    try {
      _setLoading(true);

      // Load cached data first (fast display)
      _currentUser = SharedPreferencesHelper.getUserData();

      // If logged in, refresh Firestore data
      final firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        final doc = await FirebaseService.getUser(firebaseUser.uid);
        if (doc.exists) {
          _currentUser = UserModel.fromMap(
            doc.data() as Map<String, dynamic>,
            userId: firebaseUser.uid,
          );

          // Save updated data to SharedPreferences
          await SharedPreferencesHelper.saveUserData(_currentUser!);
        }
      }
      _clearError();
    } catch (e) {
      _setError('Failed to initialize user: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Update profile (Firestore + SharedPref + FirebaseAuth display name)
  Future<bool> updateProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    try {
      _setLoading(true);

      final Map<String, dynamic> updateData = {};
      if (firstName != null) updateData['first_name'] = firstName.trim();
      if (lastName != null) updateData['last_name'] = lastName.trim();
      if (phone != null) updateData['phone'] = phone.trim();
      updateData['updatedAt'] = FieldValue.serverTimestamp();

      // Update Firestore
      await FirebaseService.updateUser(userId, updateData);

      // Fetch updated user
      final doc = await FirebaseService.getUser(userId);
      final updatedUser = UserModel.fromMap(
        doc.data() as Map<String, dynamic>,
        userId: userId,
      );

      // Save to local state + SharedPref
      _currentUser = updatedUser;
      await SharedPreferencesHelper.saveUserData(updatedUser);

      // Update FirebaseAuth display name if names changed
      if (firstName != null || lastName != null) {
        final firebaseUser = _auth.currentUser;
        if (firebaseUser != null) {
          await firebaseUser.updateDisplayName(
            '${updatedUser.firstName} ${updatedUser.lastName}',
          );
        }
      }

      _clearError();
      return true;
    } catch (e) {
      _setError('Failed to update profile: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout user (FirebaseAuth + SharedPref)
  Future<void> logout() async {
    try {
      _setLoading(true);
      await _auth.signOut();
      await SharedPreferencesHelper.clearUserData();
      _currentUser = null;
      _clearError();
    } catch (e) {
      _setError('Logout failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Reset password via Firebase Auth
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
      _clearError();
      return true;
    } on FirebaseAuthException catch (e) {
      String msg = 'Failed to send reset email';
      switch (e.code) {
        case 'user-not-found':
          msg = 'No user found for this email';
          break;
        case 'invalid-email':
          msg = 'Invalid email address';
          break;
        default:
          msg = e.message ?? msg;
      }
      _setError(msg);
      return false;
    } catch (e) {
      _setError('Failed to reset password: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // === Private helpers ===
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
