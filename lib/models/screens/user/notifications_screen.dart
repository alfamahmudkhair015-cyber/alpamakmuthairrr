import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'profile_helpers.dart';

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFFFFFFFF);
const _cb = Color(0xFFE5E7EB);
const _emerald = Color(0xFF0284C7);
const _gold = Color(0xFFFFC857);
const _tp = Color(0xFF191C1E);
const _td = Color(0xFF6D797C);
const _tm = Color(0xFFC6D2CE);
const _blue = Color(0xFF38BDF8);

class _NotifItem {
  final String title, body, time;
  final Color dotColor;
  final IconData icon;
  bool isRead;
  _NotifItem(
      {required this.title,
      required this.body,
      required this.time,
      required this.dotColor,
      required this.icon,
      this.isRead = false});
}

class _ToggleItem {
  final String title, subtitle;
  bool enabled;
  _ToggleItem(
      {required this.title, required this.subtitle, this.enabled = true});
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_ToggleItem> _toggles = [
    _ToggleItem(
        title: 'Promo & Penawaran',
        subtitle: 'Diskon dan deal spesial destinasi',
        enabled: true),
    _ToggleItem(
        title: 'Status Pemesanan',
        subtitle: 'Update tiket dan perjalanan',
        enabled: true),
    _ToggleItem(
        title: 'Newsletter',
        subtitle: 'Info destinasi wisata terbaru',
        enabled: false),
    _ToggleItem(
        title: 'Pengingat Review',
        subtitle: 'Ingatkan untuk beri ulasan',
        enabled: true),
  ];

  final List<_NotifItem> _notifs = [
    _NotifItem(
        title: 'Pemesanan Berhasil!',
        body: 'Tiket Gili Trawangan untuk 10 Jun berhasil dipesan.',
        time: '2 jam lalu',
        dotColor: Color(0xFF5ED39A),
        icon: Icons.check_circle_outline_rounded),
    _NotifItem(
        title: 'Promo Spesial Rinjani',
        body: 'Diskon 30% untuk pendakian Gunung Rinjani bulan ini!',
        time: '1 hari lalu',
        dotColor: Color(0xFFFFC857),
        icon: Icons.local_offer_outlined),
    _NotifItem(
        title: 'Berikan Ulasanmu',
        body: 'Bagaimana pengalamanmu di Pantai Kuta? Tulis review!',
        time: '2 hari lalu',
        dotColor: Color(0xFF38BDF8),
        icon: Icons.star_outline_rounded),
    _NotifItem(
        title: 'Destinasi Baru!',
        body: 'Air Terjun Benang Kelambu kini tersedia di Arunika.',
        time: '3 hari lalu',
        dotColor: Color(0xFFFFC857),
        icon: Icons.place_outlined,
        isRead: true),
    _NotifItem(
        title: 'Selamat Datang di Arunika',
        body: 'Akun kamu berhasil dibuat. Mulai jelajahi Lombok!',
        time: '5 hari lalu',
        dotColor: Color(0xFF8FA7A0),
        icon: Icons.waving_hand_outlined,
        isRead: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      body: SafeArea(
        child: Column(
          children: [
            buildTopBar(context, 'Notifikasi'),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildSectionLabel('Pengaturan Notifikasi'),
                    _buildToggles(),
                    buildSectionLabel('Notifikasi Terbaru'),
                    ..._notifs.map((n) => _buildNotifTile(n)),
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

  Widget _buildToggles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cb, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          children: List.generate(_toggles.length, (i) {
            final t = _toggles[i];
            final last = i == _toggles.length - 1;
            return Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _tp)),
                          Text(t.subtitle,
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: _td)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => t.enabled = !t.enabled),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 46,
                        height: 26,
                        decoration: BoxDecoration(
                          color: t.enabled ? _emerald : const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 200),
                          alignment: t.enabled
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
                if (!last)
                  const Divider(
                      height: 1,
                      thickness: 1,
                      color: _cb,
                      indent: 16,
                      endIndent: 16),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildNotifTile(_NotifItem n) {
    return GestureDetector(
      onTap: () => setState(() => n.isRead = true),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: n.isRead ? _cb : n.dotColor.withValues(alpha: 0.2),
                width: n.isRead ? 1 : 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: n.dotColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(n.icon, color: n.dotColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(n.title,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: n.isRead
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: _tp)),
                      ),
                      if (!n.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: n.dotColor, shape: BoxShape.circle),
                        ),
                    ]),
                    const SizedBox(height: 3),
                    Text(n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: _td, height: 1.5)),
                    const SizedBox(height: 5),
                    Text(n.time,
                        style: GoogleFonts.poppins(fontSize: 10, color: _td)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
