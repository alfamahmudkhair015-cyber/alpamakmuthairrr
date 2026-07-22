import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'profile_helpers.dart';

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFFFFFFFF);
const _cb = Color(0xFFE5E7EB);
const _emerald = Color(0xFF5ED39A);
const _emeraldB = Color(0xFF7EF2B1);
const _gold = Color(0xFFFFC857);
const _tp = Color(0xFF191C1E);
const _td = Color(0xFF6D797C);
const _blue = Color(0xFF0284C7);

class _FaqItem {
  final String question, answer;
  bool expanded;
  _FaqItem(
      {required this.question, required this.answer, this.expanded = false});
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});
  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  final List<_FaqItem> _faqs = [
    _FaqItem(
      question: 'Bagaimana cara memesan tiket wisata?',
      answer:
          'Pilih destinasi yang diinginkan, klik tombol "Booking ", lalu ikuti proses pembayaran. Tiket akan dikirim ke email kamu.',
      expanded: true,
    ),
    _FaqItem(
      question: 'Bisakah saya membatalkan pesanan?',
      answer:
          'Ya, pembatalan bisa dilakukan maks. 24 jam sebelum tanggal kunjungan. Masuk ke Riwayat Pemesanan, pilih tiket, dan klik Batalkan.',
    ),
    _FaqItem(
      question: 'Metode pembayaran apa saja yang tersedia?',
      answer:
          'Kami menerima Transfer Bank (BCA, BRI, Mandiri), GoPay, OVO, DANA, dan Saldo Dompet Arunika.',
    ),
    _FaqItem(
      question: 'Bagaimana cara refund saldo ke dompet?',
      answer:
          'Refund otomatis masuk ke Saldo Dompet dalam 1x24 jam setelah pembatalan disetujui.',
    ),
    _FaqItem(
      question: 'Apakah tiket bisa dipindahtangankan?',
      answer:
          'Tiket bersifat personal dan tidak dapat dipindahtangankan. Nama pemesan harus sesuai dengan identitas saat masuk destinasi.',
    ),
    _FaqItem(
      question: 'Jam berapa destinasi wisata dibuka?',
      answer:
          'Umumnya 08:00–18:00 WITA. Detail jam buka tersedia di halaman masing-masing destinasi.',
    ),
  ];

  List<_FaqItem> get _filtered => _query.isEmpty
      ? _faqs
      : _faqs
          .where((f) =>
              f.question.toLowerCase().contains(_query.toLowerCase()) ||
              f.answer.toLowerCase().contains(_query.toLowerCase()))
          .toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      body: SafeArea(
        child: Column(
          children: [
            buildTopBar(context, 'Pusat Bantuan'),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    buildSectionLabel('FAQ'),
                    ..._filtered.map((f) => _buildFaqTile(f)),
                    buildSectionLabel('Hubungi Kami'),
                    _buildContactRow(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cb, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(children: [
          const SizedBox(width: 14),
          const Icon(Icons.search_rounded, color: _td, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: GoogleFonts.poppins(fontSize: 13, color: _tp),
              decoration: InputDecoration(
                hintText: 'Cari pertanyaan...',
                hintStyle: GoogleFonts.poppins(fontSize: 13, color: _td),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
              child: const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.close_rounded, color: _td, size: 18),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _buildFaqTile(_FaqItem f) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: GestureDetector(
        onTap: () => setState(() => f.expanded = !f.expanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: f.expanded ? _blue.withValues(alpha: 0.3) : _cb,
                width: f.expanded ? 1.5 : 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(f.question,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: f.expanded ? _blue : _tp)),
                ),
                AnimatedRotation(
                  turns: f.expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      color: f.expanded ? _blue : _td, size: 22),
                ),
              ]),
              if (f.expanded) ...[
                const SizedBox(height: 10),
                const Divider(color: _cb, height: 1),
                const SizedBox(height: 10),
                Text(f.answer,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: _td, height: 1.6)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Row(children: [
        _contactBtn(
          icon: Icons.chat_outlined,
          label: 'WhatsApp',
          color: _emerald,
          onTap: () => launchUrl(Uri.parse('https://wa.me/6281234567890')),
        ),
        const SizedBox(width: 10),
        _contactBtn(
          icon: Icons.mail_outline_rounded,
          label: 'Email',
          color: _gold,
          onTap: () => launchUrl(Uri.parse('mailto:support@arunika.id')),
        ),
        const SizedBox(width: 10),
        _contactBtn(
          icon: Icons.photo_camera_outlined,
          label: 'Instagram',
          color: _blue,
          onTap: () => launchUrl(Uri.parse('https://instagram.com/arunika.id')),
        ),
      ]),
    );
  }

  Widget _contactBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cb, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 11, fontWeight: FontWeight.w600, color: _td)),
          ]),
        ),
      ),
    );
  }
}
