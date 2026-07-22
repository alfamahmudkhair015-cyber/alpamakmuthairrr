import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:desa_wisata/utils/constants.dart';

class BookingService {
  static final BookingService _instance = BookingService._internal();

  final Map<String, Map<String, dynamic>> _bookings = {};
  String? currentBookingId;
  bool _initialized = false;
  Future<void>? _initFuture;

  factory BookingService() {
    return _instance;
  }

  BookingService._internal() {
    _initFuture = _loadBookingsFromStorage();
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    if (_initFuture != null) {
      await _initFuture;
    }
  }

  Future<void> _loadBookingsFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('bookings_data');
    if (stored == null) {
      _initialized = true;
      return;
    }

    try {
      final savedList = jsonDecode(stored) as List<dynamic>;
      for (final item in savedList) {
        final booking = Map<String, dynamic>.from(item as Map);
        _bookings[booking['id'] as String] = booking;
      }
    } catch (_) {
      _bookings.clear();
    }

    _initialized = true;
  }

  Future<void> _saveBookingsToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = _bookings.values.toList();
    await prefs.setString('bookings_data', jsonEncode(storedList));
  }

  Future<String?> createBooking({
    required String userId,
    required String desaId,
    required String desaNama,
    required DateTime tanggalKunjungan,
    required int jumlahTiket,
    required String paket,
    required int totalHarga,
    String? catatan,
  }) async {
    await _ensureInitialized();
    final bookingId =
        'BK${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}';
    _bookings[bookingId] = {
      'id': bookingId,
      'userId': userId,
      'desaId': desaId,
      'desaNama': desaNama,
      'tanggalKunjungan': tanggalKunjungan.toIso8601String(),
      'jumlahTiket': jumlahTiket,
      'paket': paket,
      'totalHarga': totalHarga,
      'catatan': catatan ?? '',
      'status': bookingStatusProcessing,
      'paymentStatus': paymentStatusUnpaid,
      'bookingCode': bookingId,
      'createdAt': DateTime.now().toIso8601String(),
    };
    currentBookingId = bookingId;
    await _saveBookingsToStorage();
    return bookingId;
  }

  Future<bool> updatePaymentStatus(String bookingId, String status) async {
    await _ensureInitialized();
    final booking = _bookings[bookingId];
    if (booking == null) return false;
    booking['paymentStatus'] = status;
    booking['status'] = status == paymentStatusPaid
        ? bookingStatusConfirmed
        : bookingStatusPending;
    booking['paymentDate'] = DateTime.now().toIso8601String();
    await _saveBookingsToStorage();
    return true;
  }

  Future<bool> updateBookingStatus(String bookingId, String status) async {
    await _ensureInitialized();
    final booking = _bookings[bookingId];
    if (booking == null) return false;
    booking['status'] = status;
    booking['updatedAt'] = DateTime.now().toIso8601String();
    await _saveBookingsToStorage();
    return true;
  }

  Future<Map<String, dynamic>?> getBooking(String bookingId) async {
    await _ensureInitialized();
    return _bookings[bookingId];
  }

  Future<List<Map<String, dynamic>>> getAllBookings(String userId) async {
    await _ensureInitialized();
    return _bookings.values
        .where((booking) => booking['userId'] == userId)
        .toList()
      ..sort((a, b) {
        final aCreated = DateTime.parse(a['createdAt'] as String);
        final bCreated = DateTime.parse(b['createdAt'] as String);
        return bCreated.compareTo(aCreated);
      });
  }

  Future<List<Map<String, dynamic>>> getAllBookingsAdmin() async {
    await _ensureInitialized();
    return _bookings.values.toList()
      ..sort((a, b) {
        final aCreated = DateTime.parse(a['createdAt'] as String);
        final bCreated = DateTime.parse(b['createdAt'] as String);
        return bCreated.compareTo(aCreated);
      });
  }
}
