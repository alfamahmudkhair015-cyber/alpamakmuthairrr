import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'profile_helpers.dart';

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cb = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _gold = Color(0xFFFFC857);
const _tp = Color(0xFFFFFFFF);
const _td = Color(0xFF8FA7A0);
const _tm = Color(0xFFC6D2CE);
const _err = Color(0xFFFF4757);

enum BookingStatus { active, done, cancelled }

class BookingItem {
  final String id, name, location, image;
  final int price;
  final double rating;
  final DateTime date;
  final BookingStatus status;
  const BookingItem({
    required this.id,
    required this.name,
    required this.location,
    required this.image,
    required this.price,
    required this.rating,
    required this.date,
    required this.status,
  });
}

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});
  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  int _tabIndex = 0;

  final List<BookingItem> _all = [
    BookingItem(
        id: '1',
        name: 'Gunung Rinjani',
        location: 'Lombok Utara',
        image: 'assets/images/Gunung/Gunung Rinjani.jpg',
        price: 150000,
        rating: 4.9,
        date: DateTime(2025, 5, 25),
        status: BookingStatus.done),
    BookingItem(
        id: '2',
        name: 'Gili Trawangan',
        location: 'Lombok Utara',
        image: 'assets/images/Gili/Gili Trawangan 3.jpg',
        price: 75000,
        rating: 4.8,
        date: DateTime(2025, 6, 10),
        status: BookingStatus.active),
    BookingItem(
        id: '3',
        name: 'Pantai Kuta',
        location: 'Lombok Tengah',
        image: 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
        price: 35000,
        rating: 4.8,
        date: DateTime(2025, 4, 3),
        status: BookingStatus.cancelled),
    BookingItem(
        id: '4',
        name: 'Desa Adat Sade',
        location: 'Lombok Tengah',
        image: 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
        price: 25000,
        rating: 4.7,
        date: DateTime(2025, 3, 18),
        status: BookingStatus.done),
    BookingItem(
        id: '5',
        name: 'Gili Air',
        location: 'Lombok Utara',
        image: 'assets/images/Gili/Gili Air.jpg',
        price: 65000,
        rating: 4.9,
        date: DateTime(2025, 7, 1),
        status: BookingStatus.active),
  ];

  List<BookingItem> get _filtered {
    if (_tabIndex == 0) return _all;
    final status = [
      BookingStatus.active,
      BookingStatus.done,
      BookingStatus.cancelled
    ][_tabIndex - 1];
    return _all.where((b) => b.status == status).toList();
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
              buildTopBar(context, 'Riwayat Pemesanan'),
              _buildTabs(),
              Expanded(
                child: _filtered.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) => _BookingCard(item: _filtered[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['Semua', 'Aktif', 'Selesai', 'Dibatalkan'];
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
                border: Border.all(color: active ? _emerald : _cb, width: 1),
              ),
              child: Text(tabs[i],
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? _bgDeep : _td)),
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
          const Icon(Icons.receipt_long_outlined, size: 56, color: _td),
          const SizedBox(height: 14),
          Text('Belum ada pemesanan',
              style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.w600, color: _tm)),
          const SizedBox(height: 6),
          Text('Mulai jelajahi destinasi wisata Lombok!',
              style: GoogleFonts.poppins(fontSize: 12, color: _td)),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingItem item;
  const _BookingCard({required this.item});

  Color get _statusColor {
    switch (item.status) {
      case BookingStatus.done:
        return const Color(0xFF5ED39A);
      case BookingStatus.active:
        return const Color(0xFFFFC857);
      case BookingStatus.cancelled:
        return const Color(0xFFFF4757);
    }
  }

  String get _statusLabel {
    switch (item.status) {
      case BookingStatus.done:
        return 'Selesai';
      case BookingStatus.active:
        return 'Aktif';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy', 'id');
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cb, width: 1),
        boxShadow: [
          BoxShadow(
              color: _bgDeep.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: Image.asset(
                item.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: _bgLight,
                  child: const Center(
                      child: Icon(Icons.landscape_rounded,
                          color: Colors.white24, size: 40)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: _tp)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: _statusColor.withValues(alpha: 0.4),
                            width: 1),
                      ),
                      child: Text(_statusLabel,
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _statusColor)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 12, color: _gold),
                    const SizedBox(width: 4),
                    Text(item.location,
                        style: GoogleFonts.poppins(fontSize: 11, color: _td)),
                    const Spacer(),
                    const Icon(Icons.calendar_today_outlined,
                        size: 12, color: _td),
                    const SizedBox(width: 4),
                    Text(fmt.format(item.date),
                        style: GoogleFonts.poppins(fontSize: 11, color: _td)),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: _cb, height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Bayar',
                            style:
                                GoogleFonts.poppins(fontSize: 10, color: _td)),
                        Text(
                          'Rp${NumberFormat.decimalPattern('id').format(item.price)}',
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _gold),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (item.status == BookingStatus.done)
                      _ActionBtn(
                          label: 'Ulasan',
                          icon: Icons.star_outline_rounded,
                          color: _gold)
                    else if (item.status == BookingStatus.active)
                      _ActionBtn(
                          label: 'Detail',
                          icon: Icons.info_outline_rounded,
                          color: _emerald)
                    else
                      _ActionBtn(
                          label: 'Pesan Lagi',
                          icon: Icons.refresh_rounded,
                          color: _td),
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
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
