import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:desa_wisata/services/auth_service.dart';
import 'package:desa_wisata/services/booking_service.dart';
import 'package:desa_wisata/utils/colors.dart';

// ─── Color tokens (sesuaikan dengan AppColors kamu) ─────────────
// Pastikan AppColors kamu punya token berikut, atau ganti langsung:
//   AppColors.primary        → Color(0xFF00677C)
//   AppColors.primaryLight   → Color(0xFFB5EBF7)  (secondaryContainer)
//   AppColors.background     → Color(0xFFF7FAFE)
//   AppColors.card           → Colors.white
//   AppColors.grey           → Color(0xFF3D494D)
//   AppColors.lightGrey      → Color(0xFFBCC9CE)
//   AppColors.black          → Color(0xFF181C1F)
//   AppColors.white          → Colors.white

class BookingScreen extends StatefulWidget {
  final String desaId;
  final String desaNama;
  final int hargaTiket;

  const BookingScreen({
    super.key,
    required this.desaId,
    required this.desaNama,
    required this.hargaTiket,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _visitDate;
  int _ticketCount = 1;
  int _duration = 1;
  int _selectedHotel = 1; // 0 = bintang2, 1 = bintang3, 2 = bintang4
  final TextEditingController _notesController = TextEditingController();
  bool _isLoading = false;

  static const List<Map<String, String>> _hotelOptions = [
    {'title': 'Hotel Bintang 2', 'subtitle': 'Pilihan Hemat & Nyaman'},
    {'title': 'Hotel Bintang 3', 'subtitle': 'Best Value Selection'},
    {'title': 'Hotel Bintang 4', 'subtitle': 'Premium Experience'},
  ];

  static const List<String> _includes = [
    'Jemput Bandara',
    'Hotel',
    'Transportasi',
    'Tiket Wisata',
    'Driver/Guide',
  ];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id', null);
    Intl.defaultLocale = 'id';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _visitDate = picked);
  }

  int get _totalPrice {
    return widget.hargaTiket * _ticketCount * _duration;
  }

  String get _hotelLabel => _hotelOptions[_selectedHotel]['title']!;

  Future<void> _checkout() async {
    setState(() => _isLoading = true);
    await initializeDateFormatting('id', null);
    Intl.defaultLocale = 'id';

    final wisata = widget.desaNama;
    final tanggal = _visitDate != null
        ? DateFormat('d MMMM yyyy', 'id').format(_visitDate!)
        : 'Belum dipilih';
    final hotel = _hotelLabel;
    final tiket = _ticketCount;
    final durasi = _duration;
    final total = _totalPrice;
    final catatan = _notesController.text.trim();

    String message = """Halo Admin Wisata $wisata,

Saya ingin melakukan booking dengan detail berikut:

Nama Wisata : $wisata
Tanggal     : $tanggal
Durasi      : $durasi Hari
Hotel       : $hotel
Jumlah Tiket: $tiket

Total Harga : Rp ${NumberFormat.decimalPattern('id').format(total)}
""";

    if (catatan.isNotEmpty) {
      message += "\nCatatan     : $catatan\n";
    }

    message += "\nMohon informasi lebih lanjut. Terima kasih.";

    const String phoneNumber = '6285974415777';
    final Uri whatsappAppUrl = Uri.parse(
      'whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}',
    );
    final Uri whatsappWebUrl = Uri.https(
      'api.whatsapp.com',
      '/send',
      {'phone': phoneNumber, 'text': message},
    );

    bool launched = false;
    try {
      if (await canLaunchUrl(whatsappAppUrl)) {
        launched = await launchUrl(
          whatsappAppUrl,
          mode: LaunchMode.externalApplication,
        );
      }
      if (!launched) {
        launched = await launchUrl(
          whatsappWebUrl,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (_) {
      launched = false;
    }

    if (launched) {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      if (currentUser != null) {
        await BookingService().createBooking(
          userId: currentUser.id,
          desaId: widget.desaId,
          desaNama: widget.desaNama,
          tanggalKunjungan: _visitDate ?? DateTime.now(),
          jumlahTiket: _ticketCount,
          paket: _hotelLabel,
          totalHarga: total,
          catatan: catatan,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Pesanan dikirim ke WhatsApp. Cek Riwayat Pemesanan untuk status.'),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp.')),
      );
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Booking',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.black,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
        children: [
          // ── Hero Card ──────────────────────────────────────────
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRAVEL TO',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.8,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.desaNama,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.primary, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '4.9',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(120 Reviews)',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Data Diri ──────────────────────────────────────────
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(icon: Icons.person_rounded, title: 'Data Diri'),
                const SizedBox(height: 16),
                Text(
                  'Nama Lengkap',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  style:
                      GoogleFonts.poppins(fontSize: 15, color: AppColors.black),
                  decoration: InputDecoration(
                    hintText: 'Masukkan nama lengkap',
                    hintStyle: GoogleFonts.poppins(
                        color: AppColors.grey, fontSize: 14),
                    filled: true,
                    fillColor: const Color(0xFFF1F4F8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Detail Tour ────────────────────────────────────────
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                    icon: Icons.confirmation_number_rounded,
                    title: 'Detail Tour'),
                const SizedBox(height: 20),

                // Durasi
                Text(
                  'Durasi Tour (Hari)',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                _StepperRow(
                  count: _duration,
                  unit: 'Hari',
                  onDecrement: () {
                    if (_duration > 1) setState(() => _duration--);
                  },
                  onIncrement: () => setState(() => _duration++),
                ),
                const SizedBox(height: 16),

                // Peserta
                Text(
                  'Jumlah Peserta',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                _StepperRow(
                  count: _ticketCount,
                  unit: 'Orang',
                  onDecrement: () {
                    if (_ticketCount > 1) setState(() => _ticketCount--);
                  },
                  onIncrement: () {
                    if (_ticketCount < 20) setState(() => _ticketCount++);
                  },
                ),
                const SizedBox(height: 16),

                // Tanggal
                Text(
                  'Tanggal Tour',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F4F8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _visitDate != null
                                ? DateFormat('EEEE, d MMM yyyy', 'id')
                                    .format(_visitDate!)
                                : 'Pilih Tanggal',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _visitDate != null
                                  ? AppColors.black
                                  : AppColors.grey,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AppColors.lightGrey),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Pilihan Hotel ──────────────────────────────────────
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                    icon: Icons.hotel_rounded, title: 'Pilihan Hotel'),
                const SizedBox(height: 16),
                ..._hotelOptions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final opt = entry.value;
                  final isSelected = _selectedHotel == i;
                  return Padding(
                    padding: EdgeInsets.only(
                        bottom: i < _hotelOptions.length - 1 ? 10 : 0),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedHotel = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryLight.withOpacity(0.5)
                              : const Color(0xFFF1F4F8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt['title']!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    opt['subtitle']!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.lightGrey,
                                  width: 2,
                                ),
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.transparent,
                              ),
                              child: isSelected
                                  ? const Icon(Icons.circle,
                                      color: Colors.white, size: 8)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Catatan Tambahan ───────────────────────────────────
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.edit_note_rounded,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Catatan Tambahan',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(Opsional)',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style:
                      GoogleFonts.poppins(fontSize: 13, color: AppColors.black),
                  decoration: InputDecoration(
                    hintText:
                        'Request kamar twin, Membawa anak, Request private tour...',
                    hintStyle: GoogleFonts.poppins(
                      color: AppColors.darkGrey,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF1F4F8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Ringkasan Booking ──────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: const Border(
                left: BorderSide(color: AppColors.primary, width: 4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ringkasan Booking',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                    const Icon(Icons.receipt_long_rounded,
                        color: AppColors.primary),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: Color(0xFFEBEEF2)),
                const SizedBox(height: 8),
                _SummaryRow(label: 'Paket', value: '$_duration Hari'),
                const SizedBox(height: 6),
                _SummaryRow(label: 'Peserta', value: '$_ticketCount Orang'),
                const SizedBox(height: 6),
                _SummaryRow(label: 'Hotel', value: _hotelLabel),
                const SizedBox(height: 8),
                const Divider(color: Color(0xFFEBEEF2)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _includes
                      .map((item) => _IncludeChip(label: item))
                      .toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'Total Estimasi',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rp ${NumberFormat.decimalPattern('id').format(_totalPrice)}',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // ── Bottom CTA ─────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.grey),
                        ),
                        Text(
                          'Rp ${NumberFormat.decimalPattern('id').format(_totalPrice)}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Tersedia',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.grey),
                        ),
                        Text(
                          'Slot Tersedia',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF306670),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _checkout,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(Icons.chat_rounded,
                          color: AppColors.white, size: 20),
                  label: Text(
                    'Continue via WhatsApp',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared Widgets ──────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  final int count;
  final String unit;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _StepperRow({
    required this.count,
    required this.unit,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StepperBtn(icon: Icons.remove, onTap: onDecrement),
          Row(
            children: [
              Text(
                '$count',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: GoogleFonts.poppins(fontSize: 14, color: AppColors.grey),
              ),
            ],
          ),
          _StepperBtn(icon: Icons.add, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }
}

class _IncludeChip extends StatelessWidget {
  final String label;
  const _IncludeChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withOpacity(0.4),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.primary, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
