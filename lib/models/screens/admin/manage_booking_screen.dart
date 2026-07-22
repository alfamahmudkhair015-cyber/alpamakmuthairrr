import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../services/auth_service.dart';
import '../../../services/booking_service.dart';
import '../../../services/notification_service.dart';
import '../../../themes/admin_theme.dart';
import '../../../utils/constants.dart';
import '../../../widgets/admin/admin_shared_widgets.dart';

class ManageBookingScreen extends StatefulWidget {
  const ManageBookingScreen({super.key});

  @override
  State<ManageBookingScreen> createState() => _ManageBookingScreenState();
}

class _ManageBookingScreenState extends State<ManageBookingScreen> {
  int _filterIndex = 0;
  final _filters = ['Semua', 'Menunggu', 'Lunas', 'Dikonfirmasi'];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const AdminSearchBar(hint: 'Cari booking ID...'),
              const SizedBox(height: 16),

              // Filter chips
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final isActive = i == _filterIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _filterIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AdminAppTheme.primary
                              : AdminAppTheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Center(
                          child: Text(
                            _filters[i],
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? AdminAppTheme.onPrimary
                                  : AdminAppTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Booking list
              FutureBuilder<List<Map<String, dynamic>>>(
                future: BookingService().getAllBookingsAdmin(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final data = snapshot.data!;
                  final selected = _filters[_filterIndex];

                  // Admin tetap pakai booking lokal (SharedPreferences)
                  // sesuai arsitektur yang ada di proyek ini.
                  final filtered = data.where((b) {
                    final status =
                        b['status']?.toString() ?? bookingStatusPending;
                    final paymentStatus =
                        b['paymentStatus']?.toString() ?? paymentStatusUnpaid;

                    switch (selected) {
                      case 'Menunggu':
                        return status == bookingStatusPending;
                      case 'Lunas':
                        return paymentStatus == paymentStatusPaid ||
                            status == bookingStatusConfirmed;
                      case 'Dikonfirmasi':
                        return status == bookingStatusConfirmed;
                      case 'Semua':
                      default:
                        return true;
                    }
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'Booking tidak ditemukan',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AdminAppTheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: List.generate(filtered.length, (i) {
                      final booking = filtered[i];
                      final bookingId =
                          (booking['bookingCode'] ?? booking['id']).toString();
                      final desaNama = booking['desaNama']?.toString() ?? '';
                      final dateLabel =
                          booking['tanggalKunjungan']?.toString() ?? '';
                      final total = booking['totalHarga'];
                      final amountLabel =
                          total is int ? 'Rp $total' : total?.toString() ?? '-';

                      final status =
                          booking['status']?.toString() ?? bookingStatusPending;
                      final paymentStatus =
                          booking['paymentStatus']?.toString() ??
                              paymentStatusUnpaid;
                      final isPaid = paymentStatus == paymentStatusPaid ||
                          status == bookingStatusConfirmed;

                      final statusLabel = status == bookingStatusPending
                          ? 'Menunggu'
                          : status == bookingStatusConfirmed
                              ? 'Dikonfirmasi'
                              : 'Lunas';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AdminCard(
                          onTap: () => _showBookingActions(booking),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        bookingId,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AdminAppTheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        desaNama,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AdminAppTheme.onSurfaceVariant,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  StatusBadge(
                                    label: statusLabel,
                                    bg: isPaid
                                        ? AdminAppTheme.primaryContainer
                                            .withOpacity(0.2)
                                        : AdminAppTheme.errorContainer,
                                    textColor: isPaid
                                        ? AdminAppTheme.primary
                                        : AdminAppTheme.error,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: AdminAppTheme.surfaceVariant
                                          .withOpacity(0.15),
                                    ),
                                    bottom: BorderSide(
                                      color: AdminAppTheme.surfaceVariant
                                          .withOpacity(0.15),
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined,
                                        size: 16, color: AdminAppTheme.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      dateLabel,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AdminAppTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    amountLabel,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AdminAppTheme.primary,
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right,
                                      color: AdminAppTheme.onSurfaceVariant),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),

              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }

  void _showBookingActions(Map<String, dynamic> booking) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final status = booking['status']?.toString() ?? bookingStatusPending;
        final paymentStatus =
            booking['paymentStatus']?.toString() ?? paymentStatusUnpaid;
        final isPaid = paymentStatus == paymentStatusPaid ||
            status == bookingStatusConfirmed;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (booking['bookingCode'] ?? booking['id']).toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  booking['desaNama']?.toString() ?? '',
                  style: GoogleFonts.poppins(
                    color: AdminAppTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (!isPaid)
                  ElevatedButton(
                    onPressed: () async {
                      final bookingService = BookingService();

                      final bookingId = booking['id']?.toString() ??
                          booking['bookingCode']?.toString();
                      if (bookingId == null || bookingId.isEmpty) return;

                      // Update local booking
                      await bookingService.updatePaymentStatus(
                        bookingId,
                        paymentStatusPaid,
                      );

                      // Kirim notifikasi ke storage lokal
                      // (Sinkron ini tetap per-device karena sistem notification sekarang lokal)
                      await NotificationService().addNotification(
                        title: 'Pembayaran Diterima',
                        body:
                            'Pembayaran untuk booking ${(booking['bookingCode'] ?? booking['id']).toString()} telah dikonfirmasi oleh admin.',
                      );

                      if (!mounted) return;
                      Navigator.of(context).pop();
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminAppTheme.primary,
                    ),
                    child: const Text('Tandai Lunas'),
                  ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
