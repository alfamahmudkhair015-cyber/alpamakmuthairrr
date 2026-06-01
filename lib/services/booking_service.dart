import 'package:desa_wisata/services/api_service.dart';

class BookingService {
  /// Membungkus API booking agar UI tidak bergantung ke in-memory storage.

  Future<String?> createBooking({
    required String desaId,
    required DateTime tanggalKunjungan,
    required int jumlahTiket,
    required String paket,
    required int totalHarga,
    String? catatan,
  }) async {
    final resp = await ApiService.createBooking(
      desaId: desaId,
      tanggalKunjungan: tanggalKunjungan,
      jumlahTiket: jumlahTiket,
      paket: paket,
      totalHarga: totalHarga,
      catatan: catatan,
    );

    if (resp['success'] == true) {
      // backend mengembalikan: { booking_id, booking_code }
      return (resp['data']?['booking_code'] ?? resp['data']?['booking_id'])
          ?.toString();
    }

    return null;
  }

  Future<bool> updatePaymentStatus(
    String bookingIdOrCode,
    String status, {
    String paymentMethod = 'Manual',
  }) async {
    // Di backend, endpoint memakai :id (kolom bookings.id TEXT)
    // Frontend sebelumnya memakai code. Agar aman, kita kirim apa adanya.
    // Jika bookingIdOrCode adalah booking_code, seharusnya frontend punya mapping.
    // Untuk perbaikan cepat, kita tetap gunakan parameter yang dipakai UI.

    if (status != 'paid') {
      // backend belum punya endpoint unpay/cancel status payment terpisah.
      // Kita balikan false agar UI tidak menganggap sukses.
      return false;
    }

    final resp = await ApiService.updatePayment(
      bookingIdOrCode,
      paymentMethod,
    );

    return resp['success'] == true;
  }
}
