import 'dart:math';

class BookingService {
  static final BookingService _instance = BookingService._internal();

  final Map<String, Map<String, dynamic>> _bookings = {};
  String? currentBookingId;

  factory BookingService() {
    return _instance;
  }

  BookingService._internal();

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
      'status': 'pending',
      'paymentStatus': 'unpaid',
      'bookingCode': bookingId,
      'createdAt': DateTime.now().toIso8601String(),
    };
    currentBookingId = bookingId;
    return bookingId;
  }

  Future<bool> updatePaymentStatus(String bookingId, String status) async {
    final booking = _bookings[bookingId];
    if (booking == null) return false;
    booking['paymentStatus'] = status;
    booking['status'] = status == 'paid' ? 'confirmed' : 'pending';
    booking['paymentDate'] = DateTime.now().toIso8601String();
    return true;
  }

  Map<String, dynamic>? getBooking(String bookingId) {
    return _bookings[bookingId];
  }

  List<Map<String, dynamic>> getAllBookings(String userId) {
    return _bookings.values
        .where((booking) => booking['userId'] == userId)
        .toList();
  }
}
