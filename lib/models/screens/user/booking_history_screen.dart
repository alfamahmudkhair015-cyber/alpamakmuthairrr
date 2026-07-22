import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/services/auth_service.dart';
import 'package:desa_wisata/services/booking_service.dart';
import 'profile_helpers.dart';

// ─── WARNA (konsisten dengan profile & personal info screen) ──
const _surface = Color(0xFFF7F9FB);
const _surfaceCard = Color(0xFFFFFFFF);
const _surfaceHigh = Color(0xFFECEEF0);
const _primary = Color(0xFF006877);
const _bgMid = Color(0xFF03312C);
const _bgHeader = Color(0xFF06463E);
const _onSurface = Color(0xFF191C1E);
const _outline = Color(0xFF6D797C);
const _outlineVar = Color(0xFFBCC9CC);
const _gold = Color(0xFFFFC857);
const _green = Color(0xFF5ED39A);
const _red = Color(0xFFBA1A1A);

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});
  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  int _tabIndex = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _bookings = [];

  static const String _processing = 'processing';
  static const String _completed = 'confirmed';
  static const String _cancelled = 'cancelled';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBookings());
  }

  Future<void> _loadBookings() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    final bookings = user != null
        ? await BookingService().getAllBookings(user.id)
        : <Map<String, dynamic>>[];
    if (!mounted) return;
    setState(() {
      _bookings = bookings;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    if (_tabIndex == 0) return _bookings;
    final statusFilter = [_processing, _completed, _cancelled][_tabIndex - 1];
    return _bookings.where((b) => b['status'] == statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            const SizedBox(height: 12),
            _buildTabs(),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _primary))
                  : RefreshIndicator(
                      color: _primary,
                      onRefresh: _loadBookings,
                      child: _filtered.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [_buildEmpty()],
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 100),
                              itemCount: _filtered.length,
                              itemBuilder: (_, i) =>
                                  _BookingCard(booking: _filtered[i]),
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── TOP BAR ────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return buildTopBar(context, 'Riwayat Pemesanan');
  }

  // ─── TABS ───────────────────────────────────────────────────
  Widget _buildTabs() {
    final tabs = ['Semua', 'Diproses', 'Selesai', 'Dibatalkan'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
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
                color: active ? _primary : _surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color:
                        active ? _primary : _outlineVar.withValues(alpha: 0.6),
                    width: 1),
                boxShadow: active
                    ? [
                        BoxShadow(
                            color: _primary.withValues(alpha: 0.20),
                            blurRadius: 8,
                            offset: const Offset(0, 3))
                      ]
                    : [],
              ),
              child: Text(tabs[i],
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : _outline)),
            ),
          );
        }),
      ),
    );
  }

  // ─── EMPTY STATE ────────────────────────────────────────────
  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.receipt_long_outlined,
                  size: 34, color: _primary),
            ),
            const SizedBox(height: 16),
            Text('Belum ada pemesanan',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _onSurface)),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Pesanan kamu akan muncul di sini setelah melakukan booking.',
                textAlign: TextAlign.center,
                style:
                    GoogleFonts.plusJakartaSans(fontSize: 12, color: _outline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── BOOKING CARD ─────────────────────────────────────────────
class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  const _BookingCard({required this.booking});

  static const String _processing = 'processing';
  static const String _completed = 'confirmed';
  static const String _cancelled = 'cancelled';

  Color get _statusColor {
    switch (booking['status'] as String? ?? '') {
      case _completed:
        return _green;
      case _processing:
        return _gold;
      case _cancelled:
        return _red;
      default:
        return _outline;
    }
  }

  String get _statusLabel {
    switch (booking['status'] as String? ?? '') {
      case _completed:
        return 'Selesai';
      case _processing:
        return 'Sedang Diproses';
      case _cancelled:
        return 'Dibatalkan';
      default:
        return 'Menunggu';
    }
  }

  IconData get _statusIcon {
    switch (booking['status'] as String? ?? '') {
      case _completed:
        return Icons.check_circle_outline_rounded;
      case _processing:
        return Icons.hourglass_bottom_rounded;
      case _cancelled:
        return Icons.cancel_outlined;
      default:
        return Icons.schedule_rounded;
    }
  }

  String get _destinationName =>
      booking['desaNama'] as String? ?? 'Desa Wisata';

  String? get _destinationImage {
    final name = _destinationName.toLowerCase();
    final mapping = {
      'gili trawangan': 'assets/images/Gili/Gili Trawangan 3.jpg',
      'gili air': 'assets/images/Gili/Gili Air.jpg',
      'gili meno': 'assets/images/Gili/Gili Meno.jpg',
      'pantai kuta mandalika': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'pantai kuta': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'pantai tanjung aan': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      'pantai selong belanak': 'assets/images/Pantai/Pantai Selong Belanak.jpg',
      'pantai mawun': 'assets/images/Pantai/Pantai Mawun.jpg',
      'pantai senggigi': 'assets/images/Pantai/Pantai Senggigi.jpg',
      'pantai pink': 'assets/images/Pantai/Pantai Semeti.jpg',
      'bukit merese': 'assets/images/Bukit & Spot/Bukit Merese.jpg',
      'gunung rinjani': 'assets/images/Gunung/Gunung Rinjani.jpg',
      'danau segara anak': 'assets/images/Gunung/Danau Segara Anak.jpg',
      'air terjun tiu kelep':
          'assets/images/Air Terjun/Air Terjun Tiu Kelep.jpg',
      'air terjun sendang gile':
          'assets/images/Air Terjun/Air Terjun Sendang Gile.jpg',
      'desa sade': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'desa adat sade': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'desa adat ende': 'assets/images/Wisata Budaya/Desa Adat Ende.jpg',
      'sembalun': 'assets/images/Gunung/Sembalun.jpg',
    };

    for (final entry in mapping.entries) {
      if (name.contains(entry.key)) return entry.value;
    }
    return null;
  }

  DateTime get _date {
    final raw = booking['tanggalKunjungan'];
    if (raw is DateTime) return raw;
    if (raw is String) {
      try {
        return DateTime.parse(raw);
      } catch (_) {}
    }
    return DateTime.now();
  }

  int get _totalHarga => booking['totalHarga'] as int? ?? 0;
  int get _jumlahTiket => booking['jumlahTiket'] as int? ?? 0;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy', 'id');
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _outlineVar.withValues(alpha: 0.4), width: 1),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF2D4356).withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          // ── Image background sesuai destinasi
          Container(
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              image: _destinationImage != null
                  ? DecorationImage(
                      image: AssetImage(_destinationImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
              gradient: _destinationImage == null
                  ? const LinearGradient(
                      colors: [_bgMid, _bgHeader],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                if (_destinationImage == null)
                  const Center(
                    child: Icon(Icons.landscape_rounded,
                        color: Colors.white24, size: 40),
                  ),
                // Status badge overlay
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_statusIcon, size: 12, color: _statusColor),
                        const SizedBox(width: 5),
                        Text(_statusLabel,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _statusColor)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama destinasi
                Text(_destinationName,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _onSurface)),
                const SizedBox(height: 6),

                // Tanggal & tiket
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 12, color: _outline),
                    const SizedBox(width: 4),
                    Text(fmt.format(_date),
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, color: _outline)),
                    const SizedBox(width: 14),
                    const Icon(Icons.confirmation_number_outlined,
                        size: 12, color: _outline),
                    const SizedBox(width: 4),
                    Text('$_jumlahTiket tiket',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, color: _outline)),
                  ],
                ),

                const SizedBox(height: 12),
                Divider(color: _outlineVar.withValues(alpha: 0.5), height: 1),
                const SizedBox(height: 12),

                // Harga & action
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Bayar',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 10, color: _outline)),
                        Text(
                          'Rp${NumberFormat.decimalPattern('id').format(_totalHarga)}',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _primary),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _ActionBtn(
                      label: booking['status'] == _processing
                          ? 'Diproses'
                          : booking['status'] == _completed
                              ? 'Lihat Detail'
                              : 'Pesan Lagi',
                      icon: booking['status'] == _processing
                          ? Icons.hourglass_bottom_rounded
                          : booking['status'] == _completed
                              ? Icons.arrow_forward_rounded
                              : Icons.refresh_rounded,
                      color: booking['status'] == _completed
                          ? _primary
                          : booking['status'] == _processing
                              ? _gold
                              : _outline,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── ACTION BUTTON ────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _ActionBtn(
      {required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.30), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
