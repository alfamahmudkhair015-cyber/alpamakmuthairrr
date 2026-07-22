import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthService extends ChangeNotifier {
  static const String _storageKeyLastUserId = 'last_user_id';
  String _userStorageKey(String id) => 'user_data_$id';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  AuthService() {
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUserId = prefs.getString(_storageKeyLastUserId);
    if (lastUserId == null) return;

    final storedUser = await _getStoredUser(lastUserId);
    if (storedUser != null) {
      _currentUser = storedUser;
      notifyListeners();
    }
  }

  Future<UserModel?> _getStoredUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userStorageKey(userId));
    if (userData == null) return null;
    try {
      final userMap = json.decode(userData) as Map<String, dynamic>;
      return UserModel.fromJson(userMap);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveCurrentUserToStorage() async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _userStorageKey(_currentUser!.id),
      json.encode(_currentUser!.toJson()),
    );
    await prefs.setString(_storageKeyLastUserId, _currentUser!.id);
  }

  UserModel _mergeUserWithStoredData(
      UserModel freshUser, UserModel? storedUser) {
    if (storedUser == null || storedUser.id != freshUser.id) {
      return freshUser;
    }

    return UserModel(
      id: freshUser.id,
      email: freshUser.email.isNotEmpty ? freshUser.email : storedUser.email,
      name: storedUser.name.isNotEmpty ? storedUser.name : freshUser.name,
      phone: storedUser.phone.isNotEmpty ? storedUser.phone : freshUser.phone,
      role: freshUser.role.isNotEmpty ? freshUser.role : storedUser.role,
      createdAt: storedUser.createdAt,
      updatedAt: storedUser.updatedAt ?? freshUser.updatedAt,
      photoUrl: storedUser.photoUrl ?? freshUser.photoUrl,
    );
  }

  Future<void> updateCurrentUser(UserModel user) async {
    _currentUser = user;
    await _saveCurrentUserToStorage();
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _currentUser = UserModel(
        id: credential.user!.uid,
        email: credential.user!.email ?? '',
        name: credential.user!.displayName ?? 'User',
        phone: '',
        role: 'user',
        photoUrl: credential.user!.photoURL,
        createdAt: DateTime.now(),
      );

      // Try to fetch authoritative user data (role, name, photoUrl) from Firestore
      try {
        final userDocRef = FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUser!.id);
        final userDoc = await userDocRef.get();
        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>;
          _currentUser = _currentUser!.copyWith(
            role: (data['role'] ?? _currentUser!.role)
                .toString()
                .trim()
                .toLowerCase(),
            name: (data['name'] ?? _currentUser!.name).toString(),
            photoUrl: data['photoUrl'] ?? _currentUser!.photoUrl,
            phone: (data['phone'] ?? _currentUser!.phone).toString(),
            createdAt:
                data['createdAt'] != null && data['createdAt'] is Timestamp
                    ? (data['createdAt'] as Timestamp).toDate()
                    : _currentUser!.createdAt,
          );
        } else {
          // Create a minimal Firestore user record for new users
          await userDocRef.set({
            'uid': _currentUser!.id,
            'name': _currentUser!.name,
            'email': _currentUser!.email,
            'phone': _currentUser!.phone,
            'photoUrl': _currentUser!.photoUrl,
            'role': roleUser,
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      } catch (_) {
        // ignore Firestore errors here; proceed with local data
      }

      final storedUser = await _getStoredUser(_currentUser!.id);
      _currentUser = _mergeUserWithStoredData(_currentUser!, storedUser);
      await _saveCurrentUserToStorage();

      _isLoading = false;
      notifyListeners();
      return {'success': true, 'role': _currentUser!.role};
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': e.message ?? 'Login failed'};
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Network error. Please check your connection.'
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    String phone = '',
    required String password,
    String role = roleUser,
    String? adminCode,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final requestedRole = role.trim().toLowerCase();
      final normalizedRole =
          requestedRole == roleAdmin ? roleAdmin : roleUser;

      if (normalizedRole == roleAdmin &&
          adminCode?.trim() != adminRegistrationCode) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': 'Kode admin tidak valid',
        };
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user?.updateDisplayName(name);

      _currentUser = UserModel(
        id: credential.user!.uid,
        email: credential.user!.email ?? '',
        name: name,
        phone: phone,
        role: normalizedRole,
        photoUrl: null,
        createdAt: DateTime.now(),
      );

      // Ensure Firestore user record exists and read authoritative role
      try {
        final userDocRef = FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUser!.id);
        final existing = await userDocRef.get();
        if (!existing.exists) {
          await userDocRef.set({
            'uid': _currentUser!.id,
            'name': _currentUser!.name,
            'email': _currentUser!.email,
            'phone': _currentUser!.phone,
            'photoUrl': _currentUser!.photoUrl,
            'role': normalizedRole,
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } else {
          // merge basic profile fields without overwriting role
          await userDocRef.set({
            'name': _currentUser!.name,
            'email': _currentUser!.email,
            'phone': _currentUser!.phone,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        final fresh = await userDocRef.get();
        if (fresh.exists) {
          final data = fresh.data() as Map<String, dynamic>;
          _currentUser = _currentUser!.copyWith(
            role: (data['role'] ?? _currentUser!.role)
                .toString()
                .trim()
                .toLowerCase(),
            name: (data['name'] ?? _currentUser!.name).toString(),
            photoUrl: data['photoUrl'] ?? _currentUser!.photoUrl,
            phone: (data['phone'] ?? _currentUser!.phone).toString(),
            createdAt:
                data['createdAt'] != null && data['createdAt'] is Timestamp
                    ? (data['createdAt'] as Timestamp).toDate()
                    : _currentUser!.createdAt,
          );
        }
      } catch (_) {
        // ignore Firestore errors
      }

      await _saveCurrentUserToStorage();

      _isLoading = false;
      notifyListeners();
      return {'success': true, 'role': _currentUser!.role};
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': e.message ?? 'Registration failed'};
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Network error. Please check your connection.'
      };
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKeyLastUserId);
    notifyListeners();
  }

  Future<Map<String, dynamic>> loginWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await GoogleSignIn(
        scopes: ['email'],
      ).signIn();

      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();

        return {'success': false, 'message': 'Login dibatalkan'};
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      print("ID TOKEN = ${googleAuth.idToken}");
      print("ACCESS TOKEN = ${googleAuth.accessToken}");

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      final User user = userCredential.user!;

      _currentUser = UserModel(
        id: user.uid,
        email: user.email ?? '',
        name: user.displayName ?? 'User',
        phone: '',
        role: 'user',
        photoUrl: user.photoURL,
        createdAt: DateTime.now(),
      );

      // Ensure Firestore has a user record but do not overwrite an existing role
      try {
        final userDocRef = FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUser!.id);
        final existing = await userDocRef.get();
        if (!existing.exists) {
          await userDocRef.set({
            'uid': user.uid,
            'name': user.displayName ?? '',
            'email': user.email ?? '',
            'photoUrl': user.photoURL,
            'role': 'user',
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } else {
          // Merge basic profile fields but do not overwrite role
          await userDocRef.set({
            'uid': user.uid,
            'name': user.displayName ?? '',
            'email': user.email ?? '',
            'photoUrl': user.photoURL,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        // Read back authoritative Firestore values (including role)
        final freshDoc = await userDocRef.get();
        if (freshDoc.exists) {
          final data = freshDoc.data() as Map<String, dynamic>;
          _currentUser = _currentUser!.copyWith(
            role: (data['role'] ?? _currentUser!.role)
                .toString()
                .trim()
                .toLowerCase(),
            name: (data['name'] ?? _currentUser!.name).toString(),
            photoUrl: data['photoUrl'] ?? _currentUser!.photoUrl,
            phone: (data['phone'] ?? _currentUser!.phone).toString(),
            createdAt:
                data['createdAt'] != null && data['createdAt'] is Timestamp
                    ? (data['createdAt'] as Timestamp).toDate()
                    : _currentUser!.createdAt,
          );
        }
      } catch (_) {
        // ignore Firestore errors
      }

      final storedUser = await _getStoredUser(_currentUser!.id);
      _currentUser = _mergeUserWithStoredData(_currentUser!, storedUser);
      await _saveCurrentUserToStorage();

      _isLoading = false;
      notifyListeners();

      return {
        'success': true,
        'role': _currentUser!.role,
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> loginWithFacebook() async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: 'facebook_123',
      email: 'user@facebook.com',
      name: 'Facebook User',
      phone: '081234567893',
      role: 'user',
      createdAt: DateTime.now(),
    );
    notifyListeners();
    return {'success': true, 'role': _currentUser!.role};
  }
}
