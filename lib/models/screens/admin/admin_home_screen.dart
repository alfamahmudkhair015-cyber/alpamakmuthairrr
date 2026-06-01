import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

// ignore: unused_import
import 'dart:math' as math;

// ─── WARNA ADMIN ARUNIKA ──────────────────────────────────────
const _bg = Color(0xFF0B3E2B);
const _bgMid = Color(0xFF104A33);
const _bgLight = Color(0xFF176244);
const _card = Color(0xFF114736);
const _border = Color(0x2E43B372);
const _emerald = Color(0xFF3FC27C);
const _emeraldB = Color(0xFF7BFFCD);
const _gold = Color(0xFFFFC857);
const _red = Color(0xFFFF5B5B);
const _orange = Color(0xFFFF9F43);
const _blue = Color(0xFF4ECDC4);
const _purple = Color(0xFF6C63FF);
const _tPrimary = Color(0xFFFFFFFF);
const _tMuted = Color(0xFFB8D7C6);
const _tDim = Color(0xFF93B8A8);

// ═══════════════════════════════════════════════════════════════
// ADMIN HOME SCREEN
// ═══════════════════════════════════════════════════════════════
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});
  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  final List<_NavConfig> _navItems = const [
    _NavConfig(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    _NavConfig(icon: Icons.explore_rounded, label: 'Destinasi'),
    _NavConfig(icon: Icons.add_circle_rounded, label: ''),
    _NavConfig(icon: Icons.receipt_long_rounded, label: 'Pemesanan'),
    _NavConfig(icon: Icons.more_horiz_rounded, label: 'Lainnya'),
  ];

  Widget _buildScreen() {
    switch (_selectedIndex) {
      case 0:
        return const _DashboardScreen();
      case 1:
        return const _DestinationScreen();
      case 3:
        return const _PemesananScreen();
      case 4:
        return const _LainnyaMenu();
      default:
        return const _DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgMid, _bg, Color(0xFF011412)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: _buildScreen(),
      ),
      bottomNavigationBar: _AdminBottomNav(
        items: _navItems,
        selectedIndex: _selectedIndex,
        onTap: (i) {
          if (i == 2) {
            // FAB tengah: buka tambah destinasi
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _TambahDestinasiScreen()),
            );
            return;
          }
          setState(() => _selectedIndex = i);
        },
      ),
    );
  }
}

class _NavConfig {
  final IconData icon;
  final String label;
  const _NavConfig({required this.icon, required this.label});
}

// ─── ADMIN BOTTOM NAV ──────────────────────────────────────────
class _AdminBottomNav extends StatelessWidget {
  final List<_NavConfig> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _AdminBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final botPad = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 64 + botPad,
      decoration: BoxDecoration(
        color: _card,
        border: Border(top: BorderSide(color: _border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: botPad),
        child: Row(
          children: List.generate(items.length, (i) {
            final item = items[i];
            // FAB tengah
            if (i == 2) {
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  child: Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient:
                            const LinearGradient(colors: [_emerald, _emeraldB]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _emerald.withValues(alpha: 0.5),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.add, color: _bg, size: 28),
                    ),
                  ),
                ),
              );
            }
            final isActive = i == selectedIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon,
                        size: 22, color: isActive ? _emerald : _tDim),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: isActive ? _emerald : _tDim,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ─── SHARED APP BAR ────────────────────────────────────────────
class _AdminAppBar extends StatelessWidget {
  final bool showMenu;
  final Widget? trailing;
  const _AdminAppBar({this.showMenu = true, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Row(
        children: [
          if (showMenu)
            const Icon(Icons.menu_rounded, color: _tPrimary, size: 24)
          else
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: _border),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: _tPrimary,
                  size: 15,
                ),
              ),
            ),
          const Spacer(),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: _border),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: _tMuted,
                    size: 20,
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _gold,
                      shape: BoxShape.circle,
                      border: Border.all(color: _card, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (trailing != null)
            trailing!
          else
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [_emerald, _emeraldB]),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/avatar.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.person,
                    color: _bg,
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 01 — DASHBOARD SCREEN
// ═══════════════════════════════════════════════════════════════
class _DashboardScreen extends StatelessWidget {
  const _DashboardScreen();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _AdminAppBar(),
            const SizedBox(height: 16),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selamat datang,',
                      style: GoogleFonts.inter(fontSize: 12, color: _tDim)),
                  Row(
                    children: [
                      Text(
                        'Admin Arunika ',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _tPrimary,
                        ),
                      ),
                      const Text('👋', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Date range
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: _emerald, size: 14),
                    const SizedBox(width: 6),
                    Text('20 Mei - 26 Mei 2024',
                        style: GoogleFonts.inter(fontSize: 12, color: _tMuted)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Stats Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.55,
                children: const [
                  _StatCard(
                    icon: Icons.explore_rounded,
                    label: 'Total Destinasi',
                    value: '128',
                    change: '+12%',
                    changeUp: true,
                    color: _emerald,
                  ),
                  _StatCard(
                    icon: Icons.people_rounded,
                    label: 'Total Pengguna',
                    value: '2.548',
                    change: '+18%',
                    changeUp: true,
                    color: _blue,
                  ),
                  _StatCard(
                    icon: Icons.receipt_rounded,
                    label: 'Total Pemesanan',
                    value: '1.326',
                    change: '+13%',
                    changeUp: true,
                    color: _gold,
                  ),
                  _StatCard(
                    icon: Icons.payments_rounded,
                    label: 'Total Pendapatan',
                    value: 'Rp 286jt',
                    change: '+22%',
                    changeUp: true,
                    color: _purple,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Chart
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Grafik Pendapatan',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _tPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _bgLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _border),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Mingguan',
                                style: GoogleFonts.inter(
                                    fontSize: 11, color: _tMuted),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down_rounded,
                                  color: _tDim, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 130,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 100,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: _border,
                              strokeWidth: 0.5,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 100,
                                reservedSize: 36,
                                getTitlesWidget: (v, _) => Text(
                                  '${v.toInt()}j',
                                  style: GoogleFonts.inter(
                                      fontSize: 9, color: _tDim),
                                ),
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  const labels = [
                                    '20/5',
                                    '21/5',
                                    '22/5',
                                    '23/5',
                                    '24/5',
                                    '25/5',
                                    '26/5',
                                  ];
                                  final i = v.toInt();
                                  if (i < 0 || i >= labels.length)
                                    return const SizedBox();
                                  return Text(
                                    labels[i],
                                    style: GoogleFonts.inter(
                                        fontSize: 9, color: _tDim),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: const [
                                FlSpot(0, 180),
                                FlSpot(1, 210),
                                FlSpot(2, 160),
                                FlSpot(3, 320),
                                FlSpot(4, 280),
                                FlSpot(5, 350),
                                FlSpot(6, 400),
                              ],
                              isCurved: true,
                              color: _emerald,
                              barWidth: 2.5,
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    _emerald.withValues(alpha: 0.3),
                                    _emerald.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                              dotData: const FlDotData(show: false),
                            ),
                          ],
                          minY: 0,
                          maxY: 450,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String change;
  final bool changeUp;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.change,
    required this.changeUp,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (changeUp ? _emerald : _red).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      changeUp ? Icons.trending_up : Icons.trending_down,
                      size: 10,
                      color: changeUp ? _emerald : _red,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      change,
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: changeUp ? _emerald : _red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _tPrimary,
                  )),
              Text(label, style: GoogleFonts.inter(fontSize: 10, color: _tDim)),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 02 — DESTINASI SCREEN
// ═══════════════════════════════════════════════════════════════
class _DestinationScreen extends StatefulWidget {
  const _DestinationScreen();

  @override
  State<_DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<_DestinationScreen> {
  String _filter = 'Semua';

  final _destinations = [
    {
      'name': 'Pantai Kelingking',
      'location': 'Nusa Penida, Bali',
      'status': 'Aktif',
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg'
    },
    {
      'name': 'Gili Trawangan',
      'location': 'Lombok, NTB',
      'status': 'Aktif',
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg'
    },
    {
      'name': 'Gunung Rinjani',
      'location': 'Lombok, NTB',
      'status': 'Aktif',
      'image': 'assets/images/Gunung/Gunung Rinjani.jpg'
    },
    {
      'name': 'Danau Toba',
      'location': 'Sumatera Utara',
      'status': 'Nonaktif',
      'image': 'assets/images/Gunung/Danau Segara Anak.jpg'
    },
    {
      'name': 'Raja Ampat',
      'location': 'Papua Barat',
      'status': 'Aktif',
      'image': 'assets/images/Gili/Gili Air.jpg'
    },
  ];

  List get _filtered => _filter == 'Semua'
      ? _destinations
      : _destinations.where((d) => d['status'] == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AdminAppBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                Text(
                  'Dashboard',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _tPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const _TambahDestinasiScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      gradient:
                          const LinearGradient(colors: [_emerald, _emeraldB]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add, color: _bg, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Tambah',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _bg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search_rounded, color: _tDim, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      style: GoogleFonts.inter(fontSize: 13, color: _tPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari destinasi...',
                        hintStyle:
                            GoogleFonts.inter(fontSize: 12, color: _tDim),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Filter tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: ['Semua', 'Aktif', 'Nonaktif'].map((f) {
                final isActive = f == _filter;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? _emerald : _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isActive ? _emerald : _border,
                      ),
                    ),
                    child: Text(
                      f,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isActive ? _bg : _tMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final item = _filtered[i];
                return _DestCardRow(item: item);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DestCardRow extends StatelessWidget {
  final Map item;
  const _DestCardRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final isActive = item['status'] == 'Aktif';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              item['image'] as String,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: _bgLight,
                child: const Icon(Icons.landscape,
                    color: Colors.white24, size: 28),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _tPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['location'] as String,
                  style: GoogleFonts.inter(fontSize: 11, color: _tDim),
                ),
                const SizedBox(height: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isActive ? _emerald : _red).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item['status'] as String,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isActive ? _emerald : _red,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.more_vert_rounded, color: _tDim, size: 20),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 03 — TAMBAH DESTINASI SCREEN
// ═══════════════════════════════════════════════════════════════
class _TambahDestinasiScreen extends StatefulWidget {
  const _TambahDestinasiScreen();

  @override
  State<_TambahDestinasiScreen> createState() => _TambahDestinasiScreenState();
}

class _TambahDestinasiScreenState extends State<_TambahDestinasiScreen> {
  bool _isActive = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: _border),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: _tPrimary,
                        size: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Tambah Destinasi',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _tPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Upload foto
                    Container(
                      width: double.infinity,
                      height: 130,
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: _border,
                            width: 1.5,
                            style: BorderStyle.solid),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _emerald.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.cloud_upload_rounded,
                              color: _emerald,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Upload Foto Utama',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _tMuted,
                            ),
                          ),
                          Text(
                            'JPG, PNG (Maks. 5MB)',
                            style:
                                GoogleFonts.inter(fontSize: 10, color: _tDim),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    _buildLabel('Nama Destinasi'),
                    _buildTextField(hint: 'Masukkan nama destinasi'),
                    const SizedBox(height: 14),

                    _buildLabel('Lokasi'),
                    _buildTextField(
                        hint: 'Masukkan lokasi',
                        icon: Icons.location_on_rounded),
                    const SizedBox(height: 14),

                    _buildLabel('Kategori'),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Pilih kategori',
                            style:
                                GoogleFonts.inter(fontSize: 13, color: _tDim),
                          ),
                          const Spacer(),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              color: _tDim, size: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    _buildLabel('Deskripsi'),
                    Container(
                      height: 90,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _border),
                      ),
                      child: TextField(
                        maxLines: null,
                        expands: true,
                        style:
                            GoogleFonts.inter(fontSize: 13, color: _tPrimary),
                        decoration: InputDecoration(
                          hintText: 'Masukkan deskripsi destinasi',
                          hintStyle:
                              GoogleFonts.inter(fontSize: 12, color: _tDim),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _buildLabel('Harga Tiket (Mulai dari)'),
                    _buildTextField(
                        hint: 'Masukkan harga',
                        icon: Icons.attach_money_rounded),
                    const SizedBox(height: 14),

                    // Status toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Status',
                          style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _tMuted),
                        ),
                        Row(
                          children: [
                            Text(
                              _isActive ? 'Aktif' : 'Nonaktif',
                              style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: _isActive ? _emerald : _tDim),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: _isActive,
                              onChanged: (v) => setState(() => _isActive = v),
                              activeThumbColor: _emerald,
                              inactiveTrackColor: _bgLight,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Save button
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [_emerald, _emeraldB]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _emerald.withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'Simpan Destinasi',
                            style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _bg),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: GoogleFonts.inter(
              fontSize: 12, fontWeight: FontWeight.w600, color: _tMuted),
        ),
      );

  Widget _buildTextField({required String hint, IconData? icon}) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: TextField(
        style: GoogleFonts.inter(fontSize: 13, color: _tPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(fontSize: 12, color: _tDim),
          prefixIcon: icon != null ? Icon(icon, color: _tDim, size: 18) : null,
          border: InputBorder.none,
          isDense: false,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 04 — PEMESANAN SCREEN
// ═══════════════════════════════════════════════════════════════
class _PemesananScreen extends StatefulWidget {
  const _PemesananScreen();

  @override
  State<_PemesananScreen> createState() => _PemesananScreenState();
}

class _PemesananScreenState extends State<_PemesananScreen> {
  String _filter = 'Semua';

  final _orders = [
    {
      'inv': 'INV-250524-001',
      'name': 'Pantai Kelingking',
      'buyer': 'Dewi Lestari',
      'date': '26 Mei 2024 • 10:30',
      'price': 'Rp 1.250.000',
      'status': 'Selesai'
    },
    {
      'inv': 'INV-250524-002',
      'name': 'Gili Trawangan',
      'buyer': 'Rizky Pratama',
      'date': '26 Mei 2024 • 09:15',
      'price': 'Rp 860.000',
      'status': 'Dikonfirmasi'
    },
    {
      'inv': 'INV-250524-003',
      'name': 'Gunung Rinjani',
      'buyer': 'Andi Wijaya',
      'date': '25 Mei 2024 • 16:45',
      'price': 'Rp 2.100.000',
      'status': 'Diproses'
    },
    {
      'inv': 'INV-250524-004',
      'name': 'Danau Toba',
      'buyer': 'Siti Aisyah',
      'date': '25 Mei 2024 • 14:20',
      'price': 'Rp 750.000',
      'status': 'Menunggu'
    },
  ];

  List get _filtered => _filter == 'Semua'
      ? _orders
      : _orders.where((o) => o['status'] == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AdminAppBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Text(
              'Pemesanan',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _tPrimary,
              ),
            ),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search_rounded, color: _tDim, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      style: GoogleFonts.inter(fontSize: 13, color: _tPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari pemesanan...',
                        hintStyle:
                            GoogleFonts.inter(fontSize: 12, color: _tDim),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _bgLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.filter_list_rounded,
                        color: _emerald, size: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children:
                  ['Semua', 'Menunggu', 'Dikonfirmasi', 'Selesai'].map((f) {
                final isActive = f == _filter;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? _emerald : _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isActive ? _emerald : _border),
                    ),
                    child: Text(
                      f,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive ? _bg : _tMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final order = _filtered[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _DetailPemesananScreen(order: order),
                      ),
                    );
                  },
                  child: _OrderCard(order: order),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map order;
  const _OrderCard({required this.order});

  Color _statusColor(String s) {
    switch (s) {
      case 'Selesai':
        return _emerald;
      case 'Dikonfirmasi':
        return _blue;
      case 'Diproses':
        return _orange;
      default:
        return _gold;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order['status'] as String);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order['inv'] as String,
                  style: GoogleFonts.inter(fontSize: 11, color: _tDim)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order['status'] as String,
                  style: GoogleFonts.inter(
                      fontSize: 10, fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            order['name'] as String,
            style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w700, color: _tPrimary),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 12, color: _tDim),
              const SizedBox(width: 4),
              Text(order['buyer'] as String,
                  style: GoogleFonts.inter(fontSize: 11, color: _tMuted)),
              const Spacer(),
              Text(order['date'] as String,
                  style: GoogleFonts.inter(fontSize: 10, color: _tDim)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order['price'] as String,
                  style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w800, color: _gold)),
              const Icon(Icons.chevron_right_rounded, color: _tDim, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 05 — DETAIL PEMESANAN SCREEN
// ═══════════════════════════════════════════════════════════════
class _DetailPemesananScreen extends StatelessWidget {
  final Map order;
  const _DetailPemesananScreen({required this.order});

  Color _statusColor(String s) {
    switch (s) {
      case 'Selesai':
        return _emerald;
      case 'Dikonfirmasi':
        return _blue;
      case 'Diproses':
        return _orange;
      default:
        return _gold;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order['status'] as String);
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: _border),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: _tPrimary, size: 15),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Detail Pemesanan',
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _tPrimary),
                  ),
                  const Spacer(),
                  const Icon(Icons.keyboard_arrow_up_rounded,
                      color: _tDim, size: 22),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(order['inv'] as String,
                                  style: GoogleFonts.inter(
                                      fontSize: 11, color: _tDim)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  order['status'] as String,
                                  style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: color),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(order['name'] as String,
                              style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _tPrimary)),
                          const SizedBox(height: 4),
                          Text(order['date'] as String,
                              style: GoogleFonts.inter(
                                  fontSize: 11, color: _tDim)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    _sectionTitle('Detail Pemesan'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [_emerald, _emeraldB]),
                              shape: BoxShape.circle,
                            ),
                            child:
                                const Icon(Icons.person, color: _bg, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(order['buyer'] as String,
                                    style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _tPrimary)),
                                Text('rizky.pratama@email.com',
                                    style: GoogleFonts.inter(
                                        fontSize: 11, color: _tDim)),
                                Text('+62 812 3456 7890',
                                    style: GoogleFonts.inter(
                                        fontSize: 11, color: _tDim)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    _sectionTitle('Detail Pesanan'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        children: [
                          _detailRow('Jumlah Tiket', '2 Orang'),
                          _detailRow('Harga Tiket', 'Rp 425.000'),
                          _detailRow('Subtotal', 'Rp 850.000'),
                          _detailRow('Biaya Layanan', 'Rp 25.000'),
                          const Divider(color: _border, height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total',
                                  style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: _tPrimary)),
                              Text('Rp 875.000',
                                  style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: _gold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    _sectionTitle('Aksi'),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: _bgLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _border),
                            ),
                            child: Center(
                              child: Text(
                                'Ubah Status',
                                style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _tMuted),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [_emerald, _emeraldB]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'Kirim Invoice',
                                style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _bg),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: GoogleFonts.inter(
                fontSize: 13, fontWeight: FontWeight.w700, color: _tMuted)),
      );

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 12, color: _tDim)),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w600, color: _tMuted)),
          ],
        ),
      );
}

// ═══════════════════════════════════════════════════════════════
// 06 — LAINNYA MENU + SUB SCREENS
// ═══════════════════════════════════════════════════════════════
class _LainnyaMenu extends StatelessWidget {
  const _LainnyaMenu();

  @override
  Widget build(BuildContext context) {
    final menus = [
      {
        'icon': Icons.people_rounded,
        'label': 'Pengguna',
        'screen': const _PenggunaScreen(),
      },
      {
        'icon': Icons.category_rounded,
        'label': 'Kategori',
        'screen': const _KategoriScreen(),
      },
      {
        'icon': Icons.festival_rounded,
        'label': 'Event & Festival',
        'screen': const _EventScreen(),
      },
      {
        'icon': Icons.article_rounded,
        'label': 'Konten (Beriva)',
        'screen': const _KontenScreen(),
      },
      {
        'icon': Icons.star_rounded,
        'label': 'Ulasan',
        'screen': const _UlasanScreen(),
      },
      {
        'icon': Icons.bar_chart_rounded,
        'label': 'Laporan',
        'screen': const _LaporanScreen(),
      },
      {
        'icon': Icons.settings_rounded,
        'label': 'Pengaturan',
        'screen': const _PengaturanScreen(),
      },
    ];

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AdminAppBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Text(
              'Lainnya',
              style: GoogleFonts.inter(
                  fontSize: 22, fontWeight: FontWeight.w800, color: _tPrimary),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
              itemCount: menus.length,
              itemBuilder: (_, i) {
                final m = menus[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => m['screen'] as Widget),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _emerald.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(m['icon'] as IconData,
                              color: _emerald, size: 18),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          m['label'] as String,
                          style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _tPrimary),
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            color: _tDim, size: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 07 — PENGGUNA SCREEN
class _PenggunaScreen extends StatefulWidget {
  const _PenggunaScreen();

  @override
  State<_PenggunaScreen> createState() => _PenggunaScreenState();
}

class _PenggunaScreenState extends State<_PenggunaScreen> {
  String _filter = 'Semua';

  final _users = [
    {'name': 'Dewi Lestari', 'email': 'dewi.lestari@email.com', 'role': 'User'},
    {
      'name': 'Rizky Pratama',
      'email': 'rizky.pratama@email.com',
      'role': 'User'
    },
    {'name': 'Andi Wijaya', 'email': 'andi.wijaya@email.com', 'role': 'User'},
    {'name': 'Siti Aisyah', 'email': 'siti.aisyah@email.com', 'role': 'User'},
    {'name': 'Super Admin', 'email': 'admin@arunika.com', 'role': 'Admin'},
  ];

  List get _filtered => _filter == 'Semua'
      ? _users
      : _users.where((u) => u['role'] == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return _SubScreen(
      title: 'Pengguna',
      child: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search_rounded, color: _tDim, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      style: GoogleFonts.inter(fontSize: 13, color: _tPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari pengguna...',
                        hintStyle:
                            GoogleFonts.inter(fontSize: 12, color: _tDim),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _bgLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.filter_list_rounded,
                        color: _emerald, size: 15),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: ['Semua', 'Admin', 'User'].map((f) {
                final isActive = f == _filter;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: isActive ? _emerald : _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isActive ? _emerald : _border),
                    ),
                    child: Text(
                      f,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive ? _bg : _tMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final u = _filtered[i];
                final isAdmin = u['role'] == 'Admin';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: (isAdmin ? _gold : _emerald)
                              .withValues(alpha: isAdmin ? 0.2 : 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person,
                            color: isAdmin ? _gold : _emerald, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u['name']!,
                              style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _tPrimary),
                            ),
                            Text(
                              u['email']!,
                              style:
                                  GoogleFonts.inter(fontSize: 11, color: _tDim),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isAdmin ? _gold : _emerald)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          u['role']!,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isAdmin ? _gold : _emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 08 — KATEGORI SCREEN
class _KategoriScreen extends StatelessWidget {
  const _KategoriScreen();

  @override
  Widget build(BuildContext context) {
    final cats = [
      {
        'icon': Icons.beach_access,
        'name': 'Pantai',
        'count': '12 Destinasi',
        'color': _blue
      },
      {
        'icon': Icons.terrain,
        'name': 'Gunung',
        'count': '8 Destinasi',
        'color': _emerald
      },
      {
        'icon': Icons.waterfall_chart,
        'name': 'Air Terjun',
        'count': '6 Destinasi',
        'color': _purple
      },
      {
        'icon': Icons.water,
        'name': 'Danau',
        'count': '5 Destinasi',
        'color': _gold
      },
      {
        'icon': Icons.account_balance,
        'name': 'Budaya',
        'count': '7 Destinasi',
        'color': _orange
      },
    ];

    return _SubScreen(
      title: 'Kategori',
      trailing: _addButton(context),
      child: Expanded(
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          itemCount: cats.length,
          itemBuilder: (_, i) {
            final c = cats[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (c['color'] as Color).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(c['icon'] as IconData,
                        color: c['color'] as Color, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c['name'] as String,
                          style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _tPrimary),
                        ),
                        Text(c['count'] as String,
                            style:
                                GoogleFonts.inter(fontSize: 11, color: _tDim)),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_vert_rounded, color: _tDim, size: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_emerald, _emeraldB]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.add, color: _bg, size: 15),
            const SizedBox(width: 3),
            Text(
              'Tambah',
              style: GoogleFonts.inter(
                  fontSize: 11, fontWeight: FontWeight.w700, color: _bg),
            ),
          ],
        ),
      );
}

// 09 — EVENT & FESTIVAL SCREEN
class _EventScreen extends StatelessWidget {
  const _EventScreen();

  @override
  Widget build(BuildContext context) {
    final events = [
      {
        'name': 'Bali Arts Festival 2024',
        'location': 'Denpasar, Bali',
        'date': '15 Juni - 13 Juli 2024',
        'status': 'Aktif',
        'image': 'assets/images/Pantai/Pantai Mawun.jpg',
      },
      {
        'name': 'Festival Danau Toba',
        'location': 'Sumatera Utara',
        'date': '20 - 25 Juni 2024',
        'status': 'Aktif',
        'image': 'assets/images/Gunung/Danau Segara Anak.jpg',
      },
      {
        'name': 'Bau Nyale Festival',
        'location': 'Lombok, NTB',
        'date': '18 - 23 Februari 2024',
        'status': 'Nonaktif',
        'image': 'assets/images/Pantai/Pantai Senggigi.jpg',
      },
    ];

    return _SubScreen(
      title: 'Event & Festival',
      trailing: _addBtn(),
      child: Expanded(
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          itemCount: events.length,
          itemBuilder: (_, i) {
            final e = events[i];
            final isActive = e['status'] == 'Aktif';
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.asset(
                      e['image'] as String,
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(height: 100, color: _bgLight),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                e['name'] as String,
                                style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _tPrimary),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: (isActive ? _emerald : _red)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                e['status'] as String,
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: isActive ? _emerald : _red,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(e['location'] as String,
                            style:
                                GoogleFonts.inter(fontSize: 11, color: _tDim)),
                        Text(e['date'] as String,
                            style:
                                GoogleFonts.inter(fontSize: 11, color: _tDim)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _addBtn() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_emerald, _emeraldB]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.add, color: _bg, size: 15),
            const SizedBox(width: 3),
            Text('Tambah',
                style: GoogleFonts.inter(
                    fontSize: 11, fontWeight: FontWeight.w700, color: _bg)),
          ],
        ),
      );
}

// 10 — KONTEN (BERIVA) SCREEN
class _KontenScreen extends StatelessWidget {
  const _KontenScreen();

  @override
  Widget build(BuildContext context) {
    final articles = [
      {
        'title': '10 Destinasi Terbaik di Indonesia',
        'date': '20 Mei 2024',
        'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg'
      },
      {
        'title': 'Tips Traveling Aman & Nyaman',
        'date': '18 Mei 2024',
        'image': 'assets/images/Gunung/Gunung Rinjani.jpg'
      },
      {
        'title': 'Keindahan Raja Ampat',
        'date': '15 Mei 2024',
        'image': 'assets/images/Gili/Gili Trawangan 3.jpg'
      },
      {
        'title': 'Festival Terbaik di Indonesia 2024',
        'date': '10 Mei 2024',
        'image': 'assets/images/Pantai/Pantai Senggigi.jpg'
      },
      {
        'title': 'Panduan Mendaki Gunung Rinjani',
        'date': '8 Mei 2024',
        'image': 'assets/images/Gunung/Danau Segara Anak.jpg'
      },
    ];

    return _SubScreen(
      title: 'Berita & Artikel',
      trailing: _addBtn(),
      child: Expanded(
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          itemCount: articles.length,
          itemBuilder: (_, i) {
            final a = articles[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      a['image'] as String,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(width: 64, height: 64, color: _bgLight),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a['title'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _tPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(a['date'] as String,
                            style:
                                GoogleFonts.inter(fontSize: 10, color: _tDim)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.more_vert_rounded, color: _tDim, size: 18),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _addBtn() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_emerald, _emeraldB]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.add, color: _bg, size: 15),
            const SizedBox(width: 3),
            Text('Tambah',
                style: GoogleFonts.inter(
                    fontSize: 11, fontWeight: FontWeight.w700, color: _bg)),
          ],
        ),
      );
}

// 11 — ULASAN SCREEN
class _UlasanScreen extends StatelessWidget {
  const _UlasanScreen();

  @override
  Widget build(BuildContext context) {
    final reviews = [
      {
        'name': 'Dewi Lestari',
        'dest': 'Pantai Kelingking',
        'rating': 5,
        'text': 'Pemandangannya luar biasa!',
        'date': '26 Mei 2024'
      },
      {
        'name': 'Rizky Pratama',
        'dest': 'Gili Trawangan',
        'rating': 5,
        'text': 'Airnya jernih dan indah.',
        'date': '26 Mei 2024'
      },
      {
        'name': 'Andi Wijaya',
        'dest': 'Gunung Rinjani',
        'rating': 4,
        'text': 'Trek menantang tapi seru!',
        'date': '25 Mei 2024'
      },
      {
        'name': 'Siti Aisyah',
        'dest': 'Danau Toba',
        'rating': 4,
        'text': 'Tempatnya sangat nyaman.',
        'date': '25 Mei 2024'
      },
    ];

    return _SubScreen(
      title: 'Ulasan',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border)),
        child: Row(
          children: [
            Text('Semua',
                style: GoogleFonts.inter(fontSize: 11, color: _tMuted)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded,
                color: _tDim, size: 16),
          ],
        ),
      ),
      child: Expanded(
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          itemCount: reviews.length,
          itemBuilder: (_, i) {
            final r = reviews[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: _emerald.withValues(alpha: 0.15),
                            shape: BoxShape.circle),
                        child:
                            const Icon(Icons.person, color: _emerald, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['name'] as String,
                                style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _tPrimary)),
                            Text(r['dest'] as String,
                                style: GoogleFonts.inter(
                                    fontSize: 10, color: _tDim)),
                          ],
                        ),
                      ),
                      Row(
                        children: List.generate(5, (si) {
                          return Icon(
                            si < (r['rating'] as int)
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 14,
                            color: _gold,
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(r['text'] as String,
                      style: GoogleFonts.inter(fontSize: 12, color: _tMuted)),
                  const SizedBox(height: 4),
                  Text(r['date'] as String,
                      style: GoogleFonts.inter(fontSize: 10, color: _tDim)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// 12 — LAPORAN SCREEN
class _LaporanScreen extends StatelessWidget {
  const _LaporanScreen();

  @override
  Widget build(BuildContext context) {
    return _SubScreen(
      title: 'Laporan',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border)),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, color: _emerald, size: 12),
            const SizedBox(width: 5),
            Text('20 Mei - 26 Mei 2024',
                style: GoogleFonts.inter(fontSize: 10, color: _tMuted)),
          ],
        ),
      ),
      child: Expanded(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: _LaporanStatCard(
                          label: 'Pendapatan',
                          value: 'Rp 286.250.000',
                          change: '+22%',
                          up: true)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _LaporanStatCard(
                          label: 'Pemesanan',
                          value: '1.326',
                          change: '+15%',
                          up: true)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _LaporanStatCard(
                          label: 'Pengguna Baru',
                          value: '248',
                          change: '+8%',
                          up: true)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _LaporanStatCard(
                          label: 'Destinasi Aktif',
                          value: '128',
                          change: '+12%',
                          up: true)),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Grafik Pendapatan',
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _tPrimary)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (_) =>
                                FlLine(color: _border, strokeWidth: 0.5),
                          ),
                          titlesData: const FlTitlesData(
                            rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: [
                                const FlSpot(0, 180),
                                const FlSpot(1, 210),
                                const FlSpot(2, 160),
                                const FlSpot(3, 320),
                                const FlSpot(4, 280),
                                const FlSpot(5, 350),
                                const FlSpot(6, 400),
                              ],
                              isCurved: true,
                              color: _emerald,
                              barWidth: 2,
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    _emerald.withValues(alpha: 0.3),
                                    _emerald.withValues(alpha: 0.0)
                                  ],
                                ),
                              ),
                              dotData: const FlDotData(show: false),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _LaporanStatCard extends StatelessWidget {
  final String label, value, change;
  final bool up;
  const _LaporanStatCard(
      {required this.label,
      required this.value,
      required this.change,
      required this.up});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 10, color: _tDim)),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w800, color: _tPrimary)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(up ? Icons.trending_up : Icons.trending_down,
                  size: 12, color: up ? _emerald : _red),
              const SizedBox(width: 3),
              Text(change,
                  style: GoogleFonts.inter(
                      fontSize: 10,
                      color: up ? _emerald : _red,
                      fontWeight: FontWeight.w700)),
              Text(' dari minggu lalu',
                  style: GoogleFonts.inter(fontSize: 9, color: _tDim)),
            ],
          ),
        ],
      ),
    );
  }
}

// 13 — PENGATURAN SCREEN
class _PengaturanScreen extends StatelessWidget {
  const _PengaturanScreen();

  @override
  Widget build(BuildContext context) {
    final settings = [
      {'icon': Icons.person_outline_rounded, 'label': 'Profil Admin'},
      {'icon': Icons.manage_accounts_rounded, 'label': 'Manajemen Admin'},
      {'icon': Icons.settings_rounded, 'label': 'Pengaturan Aplikasi'},
      {'icon': Icons.payment_rounded, 'label': 'Metode Pembayaran'},
      {'icon': Icons.notifications_rounded, 'label': 'Notifikasi'},
      {'icon': Icons.lock_outline_rounded, 'label': 'Keamanan'},
      {'icon': Icons.backup_rounded, 'label': 'Backup Data'},
      {'icon': Icons.info_outline_rounded, 'label': 'Tentang Aplikasi'},
    ];

    return _SubScreen(
      title: 'Pengaturan',
      child: Expanded(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          child: Column(
            children: [
              ...settings.map((s) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: _border)),
                    child: Row(
                      children: [
                        Icon(s['icon'] as IconData, color: _emerald, size: 18),
                        const SizedBox(width: 14),
                        Expanded(
                            child: Text(s['label'] as String,
                                style: GoogleFonts.inter(
                                    fontSize: 13, color: _tPrimary))),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            color: _tDim, size: 18),
                      ],
                    ),
                  )),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: _red.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text('Logout',
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _red)),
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

// ─── SUB SCREEN WRAPPER ────────────────────────────────────────
class _SubScreen extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final List<Widget> children;

  _SubScreen({
    required this.title,
    this.trailing,
    required Widget child,
  }) : children = [child];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: _border),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: _tPrimary, size: 15),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(title,
                      style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _tPrimary)),
                  const Spacer(),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
