import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'platform_info.dart';

class ApiService {
  static String? _activeBaseUrl;

  static String get baseUrl {
    final url = _activeBaseUrl ?? 'http://${getApiHost()}:3000/api';
    debugPrint('API URL = $url');
    return url;
  }

  static List<String> get _baseUrls {
    final urls = getApiHosts().map((host) => 'http://$host:3000/api').toList();
    final activeBaseUrl = _activeBaseUrl;

    if (activeBaseUrl == null || urls.contains(activeBaseUrl)) {
      return urls;
    }

    return [activeBaseUrl, ...urls];
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {
        'success': false,
        'message': 'Unexpected response format from server',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Unable to decode server response: ${e.toString()}',
      };
    }
  }

  static Future<Map<String, dynamic>> _postJson(
    Uri uri,
    Map<String, dynamic> body,
  ) async {
    try {
      print('REQUEST => $uri');
      print('REQUEST BODY => ${jsonEncode(body)}');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      print('STATUS => ${response.statusCode}');
      print('BODY => ${response.body}');

      final decoded = _decodeResponse(response);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      return {
        'success': false,
        'message': decoded['message'] ?? 'Server error ${response.statusCode}',
      };
    } catch (e) {
      final s = e.toString();
      print('EXCEPTION => $s');
      return {
        'success': false,
        'message': 'Network error: $s',
      };
    }
  }

  static Future<Map<String, dynamic>> _postJsonWithFallback(
    String path,
    Map<String, dynamic> body,
  ) async {
    Map<String, dynamic>? lastNetworkError;

    for (final apiBaseUrl in _baseUrls) {
      print('Trying API base URL: $apiBaseUrl');
      final result = await _postJson(Uri.parse('$apiBaseUrl$path'), body);
      final message = result['message']?.toString() ?? '';
      final isNetworkError = result['success'] == false &&
          message.toLowerCase().startsWith('network error:');

      if (!isNetworkError) {
        _activeBaseUrl = apiBaseUrl;
        print('Selected API base URL: $_activeBaseUrl');
        return result;
      }

      lastNetworkError = result;
    }

    return {
      'success': false,
      'message': lastNetworkError?['message'] ??
          'Network error. Tried: ${_baseUrls.join(', ')}',
    };
  }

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
    print("REGISTER URL = $baseUrl/auth/register");

    return _postJsonWithFallback(
      '/auth/register',
      {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );
  }

  static Future<Map<String, dynamic>> registerAdmin({
    required String name,
    required String email,
    String phone = '',
    required String password,
    required String secret,
  }) async {
    return _postJsonWithFallback(
      '/auth/admin/register',
      {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'secret': secret,
      },
    );
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = '$baseUrl/auth/login';
    debugPrint('LOGIN URL = $url');

    return _postJsonWithFallback(
      '/auth/login',
      {
        'email': email,
        'password': password,
      },
    );
  }

  static Future<Map<String, dynamic>> loginWithSocial({
    required String provider,
    required String idToken,
  }) async {
    return _postJsonWithFallback(
      '/auth/social/$provider',
      {'idToken': idToken},
    );
  }

  static Future<Map<String, dynamic>> getMe() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/auth/me'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // Desa Wisata APIs
  static Future<Map<String, dynamic>> getAllDesa() async {
    final response = await http
        .get(Uri.parse('$baseUrl/desa'))
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getDesaById(String id) async {
    final response = await http
        .get(Uri.parse('$baseUrl/desa/$id'))
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> searchDesa(String keyword) async {
    final response = await http
        .get(Uri.parse('$baseUrl/desa/search/$keyword'))
        .timeout(const Duration(seconds: 10));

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
    final response = await http
        .post(
          Uri.parse('$baseUrl/bookings'),
          headers: await getHeaders(),
          body: jsonEncode({
            'desa_id': desaId,
            'tanggal_kunjungan':
                tanggalKunjungan.toIso8601String().split('T')[0],
            'jumlah_tiket': jumlahTiket,
            'paket': paket,
            'total_harga': totalHarga,
            'catatan': catatan ?? '',
          }),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMyBookings() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/bookings/my'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePayment(
    String bookingId,
    String paymentMethod,
  ) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/bookings/$bookingId/payment'),
          headers: await getHeaders(),
          body: jsonEncode({
            'payment_method': paymentMethod,
            'payment_status': 'paid',
          }),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // Review APIs
  static Future<Map<String, dynamic>> getReviews(String desaId) async {
    final response = await http
        .get(Uri.parse('$baseUrl/reviews/desa/$desaId'))
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addReview({
    required String desaId,
    required int rating,
    required String comment,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/reviews'),
          headers: await getHeaders(),
          body: jsonEncode({
            'desa_id': desaId,
            'rating': rating,
            'comment': comment,
          }),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // Wishlist APIs
  static Future<Map<String, dynamic>> getWishlist() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/wishlist'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addToWishlist(String desaId) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/wishlist'),
          headers: await getHeaders(),
          body: jsonEncode({'desa_id': desaId}),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> removeFromWishlist(String desaId) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/wishlist/$desaId'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // Admin APIs
  static Future<Map<String, dynamic>> getAdminStats() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/admin/stats'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAllBookingsAdmin() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/admin/bookings'),
          headers: await getHeaders(),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/admin/bookings/$bookingId/status'),
          headers: await getHeaders(),
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }
}
