import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'platform_info.dart';

class ApiService {
  static String get baseUrl => 'http://${getApiHost()}:3000/api';
  // Ganti localhost dengan IP komputer kalau pakai device/emulator
  // Contoh: 'http://192.168.1.100:3000/api'

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Auth APIs
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    String phone = '',
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  // Desa Wisata APIs
  static Future<Map<String, dynamic>> getAllDesa() async {
    final response = await http.get(Uri.parse('$baseUrl/desa'));
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getDesaById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/desa/$id'));
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> searchDesa(String keyword) async {
    final response = await http.get(Uri.parse('$baseUrl/desa/search/$keyword'));
    return jsonDecode(response.body);
  }

  // Booking APIs
  static Future<Map<String, dynamic>> createBooking({
    required String desaId,
    required DateTime tanggalKunjungan,
    required int jumlahTiket,
    required String paket,
    required int totalHarga,
    String? catatan,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: await getHeaders(),
      body: jsonEncode({
        'desa_id': desaId,
        'tanggal_kunjungan': tanggalKunjungan.toIso8601String().split('T')[0],
        'jumlah_tiket': jumlahTiket,
        'paket': paket,
        'total_harga': totalHarga,
        'catatan': catatan ?? '',
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMyBookings() async {
    final response = await http.get(
      Uri.parse('$baseUrl/bookings/my'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePayment(
    String bookingId,
    String paymentMethod,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/$bookingId/payment'),
      headers: await getHeaders(),
      body: jsonEncode({
        'payment_method': paymentMethod,
        'payment_status': 'paid',
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  // Review APIs
  static Future<Map<String, dynamic>> getReviews(String desaId) async {
    final response = await http.get(Uri.parse('$baseUrl/reviews/desa/$desaId'));
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addReview({
    required String desaId,
    required int rating,
    required String comment,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reviews'),
      headers: await getHeaders(),
      body: jsonEncode({
        'desa_id': desaId,
        'rating': rating,
        'comment': comment,
      }),
    );
    return jsonDecode(response.body);
  }

  // Wishlist APIs
  static Future<Map<String, dynamic>> getWishlist() async {
    final response = await http.get(
      Uri.parse('$baseUrl/wishlist'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addToWishlist(String desaId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wishlist'),
      headers: await getHeaders(),
      body: jsonEncode({'desa_id': desaId}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> removeFromWishlist(String desaId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/wishlist/$desaId'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  // Admin APIs
  static Future<Map<String, dynamic>> getAdminStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/stats'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAllBookingsAdmin() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/bookings'),
      headers: await getHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/bookings/$bookingId/status'),
      headers: await getHeaders(),
      body: jsonEncode({'status': status}),
    );
    return jsonDecode(response.body);
  }
}
