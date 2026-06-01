import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'booking_screen.dart';
import 'booking_detail_screen.dart';

// Catatan: Untuk menghindari tabrakan enum/model yang sudah ada di
// booking_history_screen.dart, maka di file ini kita pakai nama khusus.

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cardBorder = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _emeraldBright = Color(0xFF7EF2B1);
const _gold = Color(0xFFFFC857);
const _blue = Color(0xFF38BDF8);
const _textPrimary = Color(0xFFFFFFFF);
const _textMuted = Color(0xFFC6D2CE);
const _textDim = Color(0xFF8FA7A0);
const _err = Color(0xFFFF4757);

enum BookingListStatus { waiting, processing, confirmed, cancelled }

class BookingListModel {
  final String id;
  final String destinationName;
  final String destinationLocation;
  final String destinationImage;
  final String packageName;
  final DateTime visitDate;
  final DateTime createdAt;
  final int totalPrice;
  final int adultCount;
  final int childCount;
  final BookingListStatus status;

  const BookingListModel({
    required this.id,
    required this.destinationName,
    required this.destinationLocation,
    required this.destinationImage,
    required this.packageName,
    required this.visitDate,
    required this.createdAt,
    required this.totalPrice,
    required this.adultCount,
    required this.childCount,
    required this.status,
  });
}

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  int _tabIndex = 0;

  // Dummy data (sementara). Nantinya bisa diganti dengan API call.
  final List<BookingListModel> _bookings = [
    BookingListModel(
      id: 'ARU-200624-00123',
      destinationName: 'Pantai Kelingking',
      destinationLocation: 'Nusa Penida, Lombok',
      destinationImage: 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      packageName: 'Paket One Day Trip',
      visitDate: DateTime(2024, 6, 20),
      createdAt: DateTime(2024, 6, 19, 9, 41),
      totalPrice: 1850000,
      adultCount: 2,
      childCount: 1,
      status: BookingListStatus.confirmed,
    ),
    BookingListModel(
      id: 'ARU-100624-00089',
      destinationName: 'Gunung Rinjani',
      destinationLocation: 'Lombok Utara',
      destinationImage: 'assets/images/Gunung/Gunung Rinjani.jpg',
      packageName: 'Paket 2D1N',
      visitDate: DateTime(2024, 6, 15),
      createdAt: DateTime(2024, 6, 10, 14, 22),
      totalPrice: 3200000,
      adultCount: 3,
      childCount: 0,
      status: BookingListStatus.waiting,
    ),
    BookingListModel(
      id: 'ARU-050624-00051',
      destinationName: 'Gili Trawangan',
      destinationLocation: 'Lombok Utara',
      destinationImage: 'assets/images/Gili/Gili Trawangan 3.jpg',
      packageName: 'Paket Full Day',
      visitDate: DateTime(2024, 6, 8),
      createdAt: DateTime(2024, 6, 5, 11, 15),
      totalPrice: 975000,
      adultCount: 2,
      childCount: 0,
      status: BookingListStatus.processing,
    ),
    BookingListModel(
      id: 'ARU-010624-00034',
      destinationName: 'Pantai Mawun',
      destinationLocation: 'Lombok Tengah',
      destinationImage: 'assets/images/Pantai/Pantai Mawun.jpg',
      packageName: 'Paket One Day Trip',
      visitDate: DateTime(2024, 5, 28),
      createdAt: DateTime(2024, 5, 25, 8, 0),
      totalPrice: 420000,
      adultCount: 2,
      childCount: 0,
      status: BookingListStatus.cancelled,
    ),
  ];

  List<BookingListModel> get _filtered {
    if (_tabIndex == 0) return _bookings;
    final s = [
      BookingListStatus.waiting,
      BookingListStatus.processing,
      BookingListStatus.confirmed,
      BookingListStatus.cancelled,
    ][_tabIndex - 1];
    return _bookings.where((b) => b.status == s).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgMid, _bgDeep, Color(0xFF011412)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              _buildTabs(),
              Expanded(
                child: _filtered.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) => _BookingCard(
                          booking: _filtered[i],
                          onTap: () => Navigator.push(
                            context,
                            _fadeRoute(
                              BookingDetailScreen(
                                booking: _filtered[i],
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.fromLTRB(width * 0.05, 12, width * 0.05, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _emerald.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cardBorder),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _emerald,
                size: 17,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking Saya',
                  style: GoogleFonts.poppins(
                    fontSize: (width * 0.05).clamp(18.0, 22.0),
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                    height: 1.1,
                  ),
                ),
                Text(
                  'Kelola semua pemesanan wisatamu ✦',
                  style: GoogleFonts.poppins(
                    fontSize: (width * 0.028).clamp(10.0, 12.0),
                    color: _textDim,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              // BookingScreen di project ini butuh parameter desaId/desaNama/hargaTiket.
              // Agar tetap compile, kita arahkan dengan default dummy.
              Navigator.push(
                context,
                _fadeRoute(
                  BookingScreen(
                    desaId: 'demo',
                    desaNama: 'Destinasi Demo',
                    hargaTiket: 650000,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_emerald, _emeraldBright],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _emerald.withValues(alpha: 0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_rounded, color: _bgDeep, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Buat Booking',
                    style: GoogleFonts.poppins(
                      fontSize: (MediaQuery.of(context).size.width * 0.028)
                          .clamp(10.0, 12.0),
                      fontWeight: FontWeight.w700,
                      color: _bgDeep,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = [
      'Semua',
      'Menunggu',
      'Diproses',
      'Dikonfirmasi',
      'Dibatalkan'
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = i == _tabIndex;
          return GestureDetector(
            onTap: () => setState(() => _tabIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? _emerald : _card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? _emerald : _cardBorder,
                  width: 1,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: _emerald.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Text(
                tabs[i],
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? _bgDeep : _textDim,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _bgLight,
              shape: BoxShape.circle,
              border: Border.all(color: _cardBorder),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              size: 36,
              color: _textDim,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada booking',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Yuk mulai pesan wisata favoritmu!',
            style: GoogleFonts.poppins(fontSize: 12, color: _textDim),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingListModel booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  Color get _statusColor {
    switch (booking.status) {
      case BookingListStatus.waiting:
        return _gold;
      case BookingListStatus.processing:
        return _blue;
      case BookingListStatus.confirmed:
        return _emerald;
      case BookingListStatus.cancelled:
        return _err;
    }
  }

  String get _statusLabel {
    switch (booking.status) {
      case BookingListStatus.waiting:
        return 'Menunggu Konfirmasi';
      case BookingListStatus.processing:
        return 'Diproses';
      case BookingListStatus.confirmed:
        return 'Dikonfirmasi';
      case BookingListStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  IconData get _statusIcon {
    switch (booking.status) {
      case BookingListStatus.waiting:
        return Icons.access_time_rounded;
      case BookingListStatus.processing:
        return Icons.sync_rounded;
      case BookingListStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case BookingListStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _statusColor.withValues(alpha: 0.25),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _bgDeep.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      booking.destinationImage,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: _bgLight,
                        child: const Icon(
                          Icons.landscape_rounded,
                          color: Colors.white24,
                          size: 40,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            _bgDeep.withValues(alpha: 0.70),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _statusColor.withValues(alpha: 0.40),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_statusIcon, size: 11, color: _statusColor),
                            const SizedBox(width: 4),
                            Text(
                              _statusLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.destinationName,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 11,
                                color: _gold,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                booking.destinationLocation,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.confirmation_number_outlined,
                        size: 13,
                        color: _textDim,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.id,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _emerald,
                          ),
                        ),
                      ),
                      Text(
                        _formatDate(booking.createdAt),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: _textDim,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _infoChip(Icons.spa_outlined, booking.packageName),
                      const SizedBox(width: 8),
                      _infoChip(
                        Icons.calendar_today_outlined,
                        _formatDateShort(booking.visitDate),
                      ),
                      const SizedBox(width: 8),
                      _infoChip(
                        Icons.people_outline_rounded,
                        '${booking.adultCount + booking.childCount} orang',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: _cardBorder, height: 1),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Pembayaran',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: _textDim,
                            ),
                          ),
                          Text(
                            _formatPrice(booking.totalPrice),
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _gold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _emerald.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _cardBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: _emerald,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Detail',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _emerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: _bgLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: _textDim),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 10, color: _textMuted),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }

  String _formatDateShort(DateTime dt) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return '${dt.day} ${m[dt.month - 1]}';
  }

  String _formatPrice(int price) {
    final s = price.toString();
    final buf = StringBuffer('Rp');
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(s[i]);
      count++;
    }
    return buf.toString().split('').reversed.join();
  }
}

PageRoute _fadeRoute(Widget page) => PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    );

// Extension helper lokal supaya kode ini tidak bergantung pada colors.dart
extension ColorWithValues on Color {
  Color withValues({double alpha = 1.0}) {
    return withOpacity(alpha);
  }
}
