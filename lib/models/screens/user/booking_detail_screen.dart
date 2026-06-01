import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'booking_list_screen.dart';

// Warna (konsisten dengan UI booking_list)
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

class BookingDetailScreen extends StatelessWidget {
  final BookingListModel booking;
  const BookingDetailScreen({super.key, required this.booking});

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

  String get _statusDesc {
    switch (booking.status) {
      case BookingListStatus.waiting:
        return 'Admin akan menghubungi Anda secepatnya.';
      case BookingListStatus.processing:
        return 'Pesanan Anda sedang diproses oleh admin.';
      case BookingListStatus.confirmed:
        return 'Pesanan Anda telah dikonfirmasi oleh admin.';
      case BookingListStatus.cancelled:
        return 'Pesanan ini telah dibatalkan.';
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

  String get _pesertaText =>
      '${booking.adultCount} Dewasa${booking.childCount > 0 ? ', ${booking.childCount} Anak' : ''}';

  String _formatDate(DateTime dt) {
    const m = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }

  String _fmt(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(s[i]);
      count++;
    }
    return buf.toString().split('').reversed.join();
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
            children: [
              _buildTopBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatusBadge(),
                      const SizedBox(height: 14),
                      _buildBookingId(),
                      const SizedBox(height: 16),
                      _sectionLabel('Detail Pesanan'),
                      _buildDestCard(),
                      const SizedBox(height: 12),
                      _buildInfoCard(),
                      const SizedBox(height: 12),
                      _sectionLabel('Rincian Harga'),
                      _buildPriceCard(),
                      const SizedBox(height: 18),
                      if (booking.status == BookingListStatus.confirmed)
                        _buildEticketBtn(),
                      const SizedBox(height: 12),
                      if (booking.status != BookingListStatus.cancelled)
                        _buildWABtn(),
                      const SizedBox(height: 10),
                    ],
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
          Text(
            'Detail Booking',
            style: GoogleFonts.poppins(
              fontSize: (width * 0.047).clamp(16.0, 20.0),
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _statusColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(_statusIcon, color: _statusColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _statusColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _statusDesc,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: _textDim,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingId() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            booking.id,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _emerald,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Dibooking pada ${_formatDate(booking.createdAt)}',
            style: GoogleFonts.poppins(fontSize: 11, color: _textDim),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: _textDim,
            letterSpacing: 1.2,
          ),
        ),
      );

  Widget _buildDestCard() {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
            child: SizedBox(
              width: 80,
              height: 70,
              child: Image.asset(
                booking.destinationImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: _bgLight,
                  child: const Icon(
                    Icons.landscape_rounded,
                    color: Colors.white24,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.destinationName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                if (booking.destinationLocation.isNotEmpty)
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
                          fontSize: 11,
                          color: _textDim,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          _row('Paket Wisata', booking.packageName),
          const Divider(color: _cardBorder, height: 18),
          _row('Tanggal Kunjungan', _formatDate(booking.visitDate)),
          const Divider(color: _cardBorder, height: 18),
          _row('Jumlah Peserta', _pesertaText),
        ],
      ),
    );
  }

  Widget _buildPriceCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          _row('Total Pembayaran', 'Rp${_fmt(booking.totalPrice)}',
              valueColor: _gold, bold: true),
        ],
      ),
    );
  }

  Widget _buildEticketBtn() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_emerald, _emeraldBright],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _emerald.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'Lihat E-Ticket',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _bgDeep,
          ),
        ),
      ),
    );
  }

  Widget _buildWABtn() {
    const waNumber = '085974415777';
    // wa.me butuh format tanpa leading 0, jadi: 0859... -> 859...
    final waNumberNoLeadingZero =
        waNumber.startsWith('0') ? waNumber.substring(1) : waNumber;
    final waUrl = 'https://wa.me/$waNumberNoLeadingZero';

    return InkWell(
      onTap: () async {
        final uri = Uri.parse(waUrl);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF25D366).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF25D366).withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.chat_rounded,
              color: Color(0xFF25D366),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Hubungi Admin via WhatsApp',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF25D366),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value,
      {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 12, color: _textDim),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? _textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

extension ColorWithValues on Color {
  Color withValues({double alpha = 1.0}) => withOpacity(alpha);
}
