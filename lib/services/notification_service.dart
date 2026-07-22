import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationMessage {
  final String id;
  final String title;
  final String body;
  final String time;
  bool isRead;

  NotificationMessage({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'time': time,
      'isRead': isRead,
    };
  }

  factory NotificationMessage.fromJson(Map<String, dynamic> json) {
    return NotificationMessage(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      time: json['time'] as String,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

class NotificationService extends ChangeNotifier {
  static final NotificationService instance = NotificationService._internal();

  static const _storageKey = 'notifications_data';

  final List<NotificationMessage> _notifications = [];
  bool _initialized = false;
  Future<void>? _initFuture;

  factory NotificationService() => instance;

  NotificationService._internal() {
    _initFuture = _loadNotificationsFromStorage();
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    if (_initFuture != null) {
      await _initFuture;
    }
  }

  Future<void> _loadNotificationsFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);
    if (stored == null) {
      _initialized = true;
      return;
    }

    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      final loaded = decoded
          .map((item) => NotificationMessage.fromJson(
              Map<String, dynamic>.from(item as Map)))
          .toList();
      _notifications.clear();
      _notifications.addAll(loaded);
    } catch (_) {
      _notifications.clear();
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _saveNotificationsToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = _notifications.map((n) => n.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(storedList));
  }

  List<NotificationMessage> get notifications =>
      List.unmodifiable(_notifications.reversed);

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  Future<void> addNotification({
    required String title,
    required String body,
    bool isRead = false,
  }) async {
    await _ensureInitialized();
    final now = DateTime.now();
    final time = DateFormat('d MMM yyyy HH:mm').format(now);
    _notifications.add(NotificationMessage(
      id: 'NT${now.millisecondsSinceEpoch}',
      title: title,
      body: body,
      time: time,
      isRead: isRead,
    ));
    await _saveNotificationsToStorage();
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    await _ensureInitialized();
    final notification = _notifications.firstWhere(
      (item) => item.id == id,
      orElse: () => NotificationMessage(
        id: id,
        title: '',
        body: '',
        time: '',
      ),
    );
    if (notification.id == id && !notification.isRead) {
      notification.isRead = true;
      await _saveNotificationsToStorage();
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    await _ensureInitialized();
    for (final notification in _notifications) {
      notification.isRead = true;
    }
    await _saveNotificationsToStorage();
    notifyListeners();
  }
}
