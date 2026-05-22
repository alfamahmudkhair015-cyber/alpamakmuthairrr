import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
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

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('token');
    notifyListeners();
  }

  Future<Map<String, dynamic>> loginWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: 'google_123',
      email: 'user@gmail.com',
      name: 'Google User',
      phone: '081234567892',
      role: 'user',
      createdAt: DateTime.now(),
    );
    notifyListeners();
    return {'success': true, 'role': _currentUser!.role};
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
