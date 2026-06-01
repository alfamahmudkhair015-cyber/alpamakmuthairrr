import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import '../models/user_model.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  AuthService() {
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      try {
        final userMap = json.decode(userData) as Map<String, dynamic>;
        _currentUser = UserModel.fromJson(userMap);
        notifyListeners();
      } catch (e) {
        debugPrint('Error loading user data: $e');
      }
    }
  }

  Future<void> updateCurrentUser(UserModel user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', json.encode(_currentUser!.toJson()));
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(email: email, password: password);

      if (response['success']) {
        final userData = response['data'];
        _currentUser = UserModel(
          id: userData['id'],
          email: userData['email'],
          name: userData['name'],
          phone: userData['phone'],
          role: userData['role'],
          photoUrl: userData['photo_url'],
          createdAt: DateTime.now(),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', json.encode(_currentUser!.toJson()));
        await prefs.setString('token', userData['token']);

        _isLoading = false;
        notifyListeners();
        return {'success': true, 'role': _currentUser!.role};
      } else {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': response['message'] ?? 'Login failed'
        };
      }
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
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      if (response['success']) {
        final userData = response['data'];
        _currentUser = UserModel(
          id: userData['id'],
          email: userData['email'],
          name: userData['name'],
          phone: userData['phone'],
          role: userData['role'],
          photoUrl: userData['photo_url'],
          createdAt: DateTime.now(),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', json.encode(_currentUser!.toJson()));
        await prefs.setString('token', userData['token']);

        _isLoading = false;
        notifyListeners();
        return {'success': true, 'role': _currentUser!.role};
      } else {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': response['message'] ?? 'Registration failed'
        };
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Network error. Please check your connection.'
      };
    }
  }

  Future<Map<String, dynamic>> registerAdmin({
    required String name,
    required String email,
    String phone = '',
    required String password,
    required String secret,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.registerAdmin(
        name: name,
        email: email,
        phone: phone,
        password: password,
        secret: secret,
      );

      if (response['success']) {
        final userData = response['data'];
        _currentUser = UserModel(
          id: userData['id'],
          email: userData['email'],
          name: userData['name'],
          phone: userData['phone'],
          role: userData['role'],
          photoUrl: userData['photo_url'],
          createdAt: DateTime.now(),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', json.encode(_currentUser!.toJson()));
        await prefs.setString('token', userData['token']);

        _isLoading = false;
        notifyListeners();
        return {'success': true, 'role': _currentUser!.role};
      } else {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': response['message'] ?? 'Admin registration failed'
        };
      }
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
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('token');
    notifyListeners();
  }

  Future<Map<String, dynamic>> loginWithGoogle() async {
    return _loginWithSocialProvider(
      provider: 'google',
      signIn: () async {
        // Use google_sign_in only on Android/iOS platforms.
        final GoogleSignInAccount? account = await GoogleSignIn().signIn();
        if (account == null) {
          return null; // user cancelled
        }

        final GoogleSignInAuthentication auth = await account.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: auth.accessToken,
          idToken: auth.idToken,
        );

        final userCredential =
            await FirebaseAuth.instance.signInWithCredential(credential);
        return userCredential.user;
      },
    );
  }

  Future<Map<String, dynamic>> loginWithFacebook() async {
    return _loginWithSocialProvider(
      provider: 'facebook',
      signIn: () async {
        final LoginResult result = await FacebookAuth.instance.login();
        if (result.status != LoginStatus.success) {
          return null; // cancelled or failed
        }

        final AccessToken accessToken = result.accessToken!;
        final credential = FacebookAuthProvider.credential(
          accessToken.token,
        );

        final userCredential =
            await FirebaseAuth.instance.signInWithCredential(credential);
        return userCredential.user;
      },
    );
  }

  Future<Map<String, dynamic>> _loginWithSocialProvider({
    required String provider,
    required Future<User?> Function() signIn,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await signIn();
      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': 'Login dibatalkan',
        };
      }

      final String idToken = await user.getIdToken() ?? '';

      final response = await ApiService.loginWithSocial(
        provider: provider,
        idToken: idToken,
      );

      if (response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>;
        _currentUser = UserModel(
          id: data['id'],
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          phone: data['phone'] ?? '',
          role: data['role'] ?? 'user',
          photoUrl: data['photo_url'],
          createdAt: DateTime.now(),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', json.encode(_currentUser!.toJson()));
        final token = data['token'] as String? ?? '';
        if (token.isNotEmpty) {
          await prefs.setString('token', token);
        }

        _isLoading = false;
        notifyListeners();
        return {'success': true, 'role': _currentUser!.role};
      }

      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': response['message'] ?? 'Social login failed'
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Social login error: ${e.toString()}',
      };
    }
  }
}
