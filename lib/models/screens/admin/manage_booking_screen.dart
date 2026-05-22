import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:desa_wisata/utils/colors.dart';

class ManageBookingScreen extends StatelessWidget {
  const ManageBookingScreen({super.key});

  Future<void> _updateBookingStatus(String bookingId, String newStatus) async {
    // Dummy implementation
    debugPrint('Updating booking $bookingId to $newStatus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.white,
        onRefresh: () async {},
        child: _buildDummyBookings(context),
      ),
    );
  }

  Widget _buildDummyBookings(BuildContext context) {
    final dummyBookings = [
      {
        'id': '1',
        'desaNama': 'Desa Wisata Batu',
        'tanggalKunjungan': DateTime.now().add(const Duration(days: 1)),
        'jumlahTiket': 2,
        'paket': 'Reguler',
        'totalHarga': 50000,
        'status': 'pending',
        'namaPemesan': 'John Doe',
      },
      {
        'id': '2',
        'desaNama': 'Desa Wisata Candi',
        'tanggalKunjungan': DateTime.now().add(const Duration(days: 2)),
        'jumlahTiket': 4,
        'paket': 'Premium',
        'totalHarga': 200000,
        'status': 'confirmed',
        'namaPemesan': 'Jane Smith',
      },
      {
        'id': '3',
        'desaNama': 'Desa Wisata Gunung',
        'tanggalKunjungan': DateTime.now().add(const Duration(days: 3)),
        'jumlahTiket': 1,
        'paket': 'VIP',
        'totalHarga': 150000,
        'status': 'paid',
        'namaPemesan': 'Bob Johnson',
      },
    ];

    final bookingCount = dummyBookings.length;
    final pendingCount =
        dummyBookings.where((b) => b['status'] == 'pending').length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        _buildOverviewHeader(bookingCount, pendingCount),
        const SizedBox(height: 16),
        ...dummyBookings.map((booking) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildBookingCard(context, booking['id'] as String, booking),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildOverviewHeader(int total, int pending) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withAlpha(10),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Booking',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  total.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withAlpha(10),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pending',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pending.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(
    BuildContext context,
    String bookingId,
    Map<String, dynamic> data,
  ) {
    final status = (data['status'] as String?) ?? 'pending';
    final bookingDate = _parseBookingDate(data['tanggalKunjungan']);
    final totalHarga = data['totalHarga'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        data['desaNama'] ?? 'Desa Wisata',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getStatusText(status),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _detailChip(
                      icon: Icons.calendar_today,
                      label: bookingDate,
                    ),
                    _detailChip(
                      icon: Icons.confirmation_number,
                      label: '${data['jumlahTiket'] ?? 0} tiket',
                    ),
                    _detailChip(
                      icon: Icons.person,
                      label:
                          data['namaPemesan'] ?? 'Nama pemesan tidak tersedia',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Paket: ${data['paket'] ?? 'Reguler'}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.darkGrey,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Harga',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Rp ${NumberFormat.decimalPattern('id').format(totalHarga)}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primaryLight,
                      size: 24,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (status == 'pending')
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightGrey.withAlpha(128),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _updateBookingStatus(bookingId, 'cancelled'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Tolak'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _updateBookingStatus(bookingId, 'confirmed'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Konfirmasi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.darkGrey),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.darkGrey,
            ),
          ),
        ],
      ),
    );
  }

  String _parseBookingDate(dynamic value) {
    if (value is DateTime) {
      return DateFormat('dd MMM yyyy', 'id').format(value);
    }
    return '-';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'paid':
        return AppColors.success;
      case 'confirmed':
        return AppColors.primary;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.secondary;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'DIBAYAR';
      case 'confirmed':
        return 'DITERIMA';
      case 'cancelled':
        return 'DIBATALKAN';
      default:
        return 'PENDING';
    }
  }
}
