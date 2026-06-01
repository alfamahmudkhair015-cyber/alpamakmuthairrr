import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:desa_wisata/utils/colors.dart';
import 'package:desa_wisata/models/screens/user/booking_screen.dart';

// ─── WARNA (sama dengan user_home_screen) ──────────────────────
const _bgDeep = Color(0xFF021E1C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cb = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _emeraldB = Color(0xFF7EF2B1);
const _gold = Color(0xFFFFC857);
const _goldD = Color(0xFFE6A817);
const _tp = Color(0xFFFFFFFF);
const _tm = Color(0xFFC6D2CE);
const _td = Color(0xFF8FA7A0);

// ─── MODEL PAKET ───────────────────────────────────────────────
class _PaketWisata {
  final String nama;
  final int harga;
  final String deskripsi;
  final bool terpopuler;

  const _PaketWisata({
    required this.nama,
    required this.harga,
    required this.deskripsi,
    this.terpopuler = false,
  });
}

// ═══════════════════════════════════════════════════════════════
// DESA DETAIL SCREEN
// ═══════════════════════════════════════════════════════════════
class DesaDetailScreen extends StatefulWidget {
  final String desaId;
  final Map<String, dynamic> desaData;

  const DesaDetailScreen({
    super.key,
    required this.desaId,
    required this.desaData,
  });

  @override
  State<DesaDetailScreen> createState() => _DesaDetailScreenState();
}

class _DesaDetailScreenState extends State<DesaDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _favCtrl;
  bool _isFavorite = false;
  int _selectedPaket = 0;

  final List<_PaketWisata> _paketList = const [
    _PaketWisata(
      nama: 'Paket One Day Trip',
      harga: 650000,
      deskripsi:
          'Termasuk transport, tiket masuk, makan siang, dan pemandu wisata berpengalaman.',
      terpopuler: true,
    ),
    _PaketWisata(
      nama: 'Paket 2D1N',
      harga: 1250000,
      deskripsi:
          'Paket menginap 1 malam, termasuk sarapan, transport, tiket, dan guide full day.',
    ),
    _PaketWisata(
      nama: 'Paket 3D2N',
      harga: 2200000,
      deskripsi:
          'Paket lengkap 3 hari 2 malam, semua destinasi terbaik dijelajahi bersama.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _favCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _favCtrl.dispose();
    super.dispose();
  }

  String _fmt(dynamic price) {
    final n = price is int
        ? price
        : int.tryParse(price.toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    return NumberFormat.decimalPattern('id').format(n);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final height = mq.size.height;
    final botPad = mq.padding.bottom;

    final data = widget.desaData;
    final name = data['nama'] as String? ?? 'Destinasi';
    final location = data['lokasi'] as String? ?? 'Indonesia';
    final rating = data['rating'] ?? 4.8;
    final image = data['image_url'] as String? ?? '';
    final desc = data['deskripsi'] as String? ??
        'Nikmati keindahan alam dan pengalaman tak terlupakan di destinasi ini.';
    final jamBuka = data['jam_buka'] as String? ?? '08:00 - 18:00';
    final distance = data['distance'] as String? ?? '';

    final selectedPrice = _paketList[_selectedPaket].harga;
    final heroH = (height * 0.32).clamp(240.0, 320.0);
    final hPad = width * 0.05;
    final btnH = (height * 0.068).clamp(48.0, 58.0);

    return Scaffold(
      backgroundColor: _bgDeep,
      body: Stack(
        children: [
          // ── SCROLLABLE BODY ──────────────────────────────────
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── HERO ──────────────────────────────────────────
              SliverAppBar(
                expandedHeight: heroH,
                pinned: true,
                stretch: true,
                backgroundColor: _bgDeep,
                elevation: 0,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [
                    StretchMode.zoomBackground,
                    StretchMode.blurBackground,
                  ],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: _bgLight,
                          child: const Center(
                            child: Icon(Icons.landscape_rounded,
                                color: Colors.white24, size: 72),
                          ),
                        ),
                      ),
                      // gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.40),
                              Colors.transparent,
                              Colors.transparent,
                              _bgDeep,
                            ],
                            stops: const [0.0, 0.25, 0.55, 1.0],
                          ),
                        ),
                      ),
                      // rating badge hero
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.60),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _cb),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: _gold, size: 14),
                              const SizedBox(width: 5),
                              Text(
                                '$rating (230)',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _tp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── KONTEN ────────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  color: _bgDeep,
                  padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama + Favorit
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: GoogleFonts.poppins(
                                fontSize: (width * 0.063).clamp(22.0, 28.0),
                                fontWeight: FontWeight.w800,
                                color: _tp,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              setState(() => _isFavorite = !_isFavorite);
                              _isFavorite
                                  ? _favCtrl.forward()
                                  : _favCtrl.reverse();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: _isFavorite
                                    ? const Color(0xFFFF4757).withOpacity(0.15)
                                    : _card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isFavorite
                                      ? const Color(0xFFFF4757).withOpacity(0.4)
                                      : _cb,
                                ),
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  _isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  key: ValueKey(_isFavorite),
                                  color: _isFavorite
                                      ? const Color(0xFFFF4757)
                                      : _td,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Lokasi
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(children: [
                          const Icon(Icons.location_on_rounded,
                              size: 14, color: _gold),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '$location${distance.isNotEmpty ? ' ($distance)' : ''}',
                              style:
                                  GoogleFonts.poppins(fontSize: 13, color: _td),
                            ),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 16),

                      // Stat Cards
                      Row(children: [
                        _statCard('Buka', jamBuka.replaceAll(' - ', '\n')),
                        SizedBox(width: width * 0.02),
                        _statCard(
                            'Mulai dari', 'Rp ${_fmt(_paketList.first.harga)}',
                            valueColor: _gold),
                        SizedBox(width: width * 0.02),
                        _statCard(
                            'Jarak', distance.isNotEmpty ? distance : '–'),
                      ]),

                      const SizedBox(height: 14),

                      // Avatar stack
                      _avatarRow(width),

                      _divider(),

                      // Deskripsi
                      Text('Deskripsi',
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _tp)),
                      const SizedBox(height: 10),
                      _ExpandableText(text: desc),

                      _divider(),

                      // Fasilitas
                      Text('Fasilitas',
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _tp)),
                      const SizedBox(height: 12),
                      _facilityRow(),

                      _divider(),

                      // Pilih Paket
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Pilih Paket Wisata',
                              style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _tp)),
                          Text('Lihat semua',
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _emerald)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(
                        _paketList.length,
                        (i) => _PaketCard(
                          paket: _paketList[i],
                          isSelected: _selectedPaket == i,
                          onTap: () => setState(() => _selectedPaket = i),
                          fmt: _fmt,
                        ),
                      ),

                      // Bottom spacing
                      SizedBox(height: btnH + botPad + 36),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── TOP BAR FLOATING ──────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: hPad, vertical: height * 0.012),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _topBtn(Icons.arrow_back_ios_new_rounded, width,
                        () => Navigator.pop(context)),
                    _topBtn(Icons.more_vert_rounded, width, () {}),
                  ],
                ),
              ),
            ),
          ),

          // ── BOTTOM BAR ────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _bgDeep.withOpacity(0.0),
                    _bgDeep.withOpacity(0.95),
                    _bgDeep,
                  ],
                  stops: const [0.0, 0.3, 1.0],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                      hPad, height * 0.012, hPad, height * 0.018),
                  child: Row(children: [
                    // Harga
                    SizedBox(
                      width: width * 0.32,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Harga terpilih',
                              style: GoogleFonts.poppins(
                                  fontSize: 10, color: _td)),
                          ShaderMask(
                            shaderCallback: (b) =>
                                const LinearGradient(colors: [_gold, _goldD])
                                    .createShader(b),
                            child: Text(
                              'Rp ${_fmt(selectedPrice)}',
                              style: GoogleFonts.poppins(
                                fontSize: (width * 0.045).clamp(16.0, 20.0),
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            _paketList[_selectedPaket].nama,
                            style:
                                GoogleFonts.poppins(fontSize: 10, color: _td),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: width * 0.03),

                    // Tombol Pesan
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => BookingScreen(
                              desaId: widget.desaId,
                              desaNama: name,
                              hargaTiket: selectedPrice,
                            ),
                            transitionsBuilder: (_, a, __, child) =>
                                SlideTransition(
                              position: Tween<Offset>(
                                      begin: const Offset(0, 1),
                                      end: Offset.zero)
                                  .animate(CurvedAnimation(
                                      parent: a, curve: Curves.easeOutCubic)),
                              child: child,
                            ),
                          ),
                        ),
                        child: Container(
                          height: btnH,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [_emerald, _emeraldB]),
                            borderRadius: BorderRadius.circular(
                                (btnH * 0.3).clamp(14.0, 18.0)),
                            boxShadow: [
                              BoxShadow(
                                color: _emerald.withOpacity(0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_month_rounded,
                                    color: _bgDeep, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Pesan Sekarang',
                                  style: GoogleFonts.poppins(
                                    fontSize: (width * 0.036).clamp(12.0, 15.0),
                                    fontWeight: FontWeight.w800,
                                    color: _bgDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: width * 0.025),

                    // Tombol WhatsApp
                    Container(
                      width: btnH,
                      height: btnH,
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(
                            (btnH * 0.3).clamp(14.0, 18.0)),
                        border: Border.all(color: _cb),
                      ),
                      child: const Icon(Icons.chat_rounded,
                          color: Color(0xFF25D366), size: 22),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── HELPERS ──────────────────────────────────────────────────

  Widget _topBtn(IconData icon, double width, VoidCallback onTap) {
    final size = (width * 0.1).clamp(36.0, 44.0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.40),
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon,
            color: Colors.white, size: (width * 0.042).clamp(16.0, 20.0)),
      ),
    );
  }

  Widget _statCard(String label, String value, {Color? valueColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cb),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 10, color: _td, fontWeight: FontWeight.w500)),
            const SizedBox(height: 5),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? _tp,
                    height: 1.3)),
          ],
        ),
      ),
    );
  }

  Widget _avatarRow(double width) {
    const colors = [_emerald, _gold, Color(0xFF6C63FF)];
    return Row(
      children: [
        SizedBox(
          width: 68,
          height: 26,
          child: Stack(
            children: List.generate(
              3,
              (i) => Positioned(
                left: i * 19.0,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: colors[i],
                    shape: BoxShape.circle,
                    border: Border.all(color: _bgDeep, width: 2),
                  ),
                  child:
                      const Icon(Icons.person, size: 12, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('199+ orang sudah berkunjung',
            style: GoogleFonts.poppins(fontSize: 12, color: _td)),
      ],
    );
  }

  Widget _divider() => Container(
        height: 1,
        color: _cb,
        margin: const EdgeInsets.symmetric(vertical: 18),
      );

  Widget _facilityRow() {
    final chips = [
      [Icons.directions_bus_outlined, 'Transport'],
      [Icons.headset_mic_outlined, 'Guide'],
      [Icons.restaurant_outlined, 'Makan'],
      [Icons.confirmation_number_outlined, 'Tiket Masuk'],
      [Icons.camera_alt_outlined, 'Spot Foto'],
      [Icons.wifi, 'Wi-Fi'],
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips
          .map((c) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _cb),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(c[0] as IconData, size: 14, color: _emerald),
                  const SizedBox(width: 6),
                  Text(c[1] as String,
                      style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _tm)),
                ]),
              ))
          .toList(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// PAKET CARD
// ═══════════════════════════════════════════════════════════════
class _PaketCard extends StatelessWidget {
  final _PaketWisata paket;
  final bool isSelected;
  final VoidCallback onTap;
  final String Function(dynamic) fmt;

  const _PaketCard({
    required this.paket,
    required this.isSelected,
    required this.onTap,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? _emerald.withOpacity(0.08) : _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _emerald : _cb,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left accent bar
            if (isSelected)
              Container(
                width: 3,
                height: 70,
                decoration: BoxDecoration(
                  color: _emerald,
                  borderRadius: BorderRadius.circular(3),
                ),
                margin: const EdgeInsets.only(right: 12),
              ),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Baris 1: Nama + Radio dot
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          paket.nama,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _tp,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? _emerald : Colors.transparent,
                          border: Border.all(
                            color: isSelected ? _emerald : _td,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Center(
                                child:
                                    Icon(Icons.circle, size: 7, color: _bgDeep))
                            : null,
                      ),
                    ],
                  ),

                  // Baris 2: Harga
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        'Rp ${fmt(paket.harga)}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _gold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ orang',
                        style: GoogleFonts.poppins(fontSize: 10, color: _td),
                      ),
                    ],
                  ),

                  // Deskripsi
                  const SizedBox(height: 6),
                  Text(
                    paket.deskripsi,
                    style: GoogleFonts.poppins(
                        fontSize: 11.5, color: _td, height: 1.55),
                  ),

                  // Badge terpopuler
                  if (paket.terpopuler) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _emerald.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _emerald.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 10, color: _emerald),
                          const SizedBox(width: 4),
                          Text(
                            'Terpopuler',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// EXPANDABLE TEXT
// ═══════════════════════════════════════════════════════════════
class _ExpandableText extends StatefulWidget {
  final String text;
  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 300),
          firstChild: Text(
            widget.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style:
                GoogleFonts.poppins(fontSize: 12.5, color: _td, height: 1.75),
          ),
          secondChild: Text(
            widget.text,
            style:
                GoogleFonts.poppins(fontSize: 12.5, color: _td, height: 1.75),
          ),
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Text(
            _expanded ? 'Sembunyikan' : 'Selengkapnya',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _emerald,
            ),
          ),
        ),
      ],
    );
  }
}
