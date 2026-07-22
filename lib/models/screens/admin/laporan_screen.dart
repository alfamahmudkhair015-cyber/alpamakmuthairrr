import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../themes/admin_theme.dart';
import '../../../widgets/admin/admin_shared_widgets.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Laporan Bulan Ini',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AdminAppTheme.onSurface,
                        ),
                      ),
                      Text(
                        'Oktober 2023',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AdminAppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AdminAppTheme.primaryContainer.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.download,
                        color: AdminAppTheme.primary, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stats cards row
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.shopping_cart,
                      iconColor: AdminAppTheme.primary,
                      iconBg: AdminAppTheme.primaryContainer.withOpacity(0.2),
                      label: 'Total Booking',
                      value: '156',
                      badge: '+24%',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.trending_up,
                      iconColor: AdminAppTheme.secondary,
                      iconBg: AdminAppTheme.secondaryContainer.withOpacity(0.2),
                      label: 'Pendapatan',
                      value: 'Rp 24M',
                      badge: '+12%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.group,
                      iconColor: AdminAppTheme.tertiary,
                      iconBg: AdminAppTheme.tertiaryContainer.withOpacity(0.2),
                      label: 'Pengunjung',
                      value: '3.245',
                      badge: '+18%',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.location_city,
                      iconColor: AdminAppTheme.success,
                      iconBg: AdminAppTheme.success.withOpacity(0.2),
                      label: 'Desa Aktif',
                      value: '12',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Chart area
              const _TrendCard(),
              const SizedBox(height: 24),

              // Top villages
              const _TopVillageCard(),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }
}

class _TrendCard extends StatefulWidget {
  const _TrendCard();

  @override
  State<_TrendCard> createState() => _TrendCardState();
}

class _TrendCardState extends State<_TrendCard> {
  int _activeIndex = 0;
  final _labels = ['Minggu', 'Bulan', 'Tahun'];

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tren Booking',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminAppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _AreaChartPainter(),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_labels.length, (i) {
              return GestureDetector(
                onTap: () => setState(() => _activeIndex = i),
                child: _ChartTypeBtn(
                  label: _labels[i],
                  active: i == _activeIndex,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ChartTypeBtn extends StatelessWidget {
  final String label;
  final bool active;
  const _ChartTypeBtn({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AdminAppTheme.primary.withOpacity(0.2),
                  blurRadius: 8,
                )
              ]
            : [],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color:
              active ? AdminAppTheme.primary : AdminAppTheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AdminAppTheme.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AdminAppTheme.primary.withOpacity(0.3),
          AdminAppTheme.primary.withOpacity(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final controlPoints = [
      Offset(0, size.height * 0.7),
      Offset(size.width * 0.15, size.height * 0.65),
      Offset(size.width * 0.3, size.height * 0.5),
      Offset(size.width * 0.45, size.height * 0.6),
      Offset(size.width * 0.6, size.height * 0.4),
      Offset(size.width * 0.75, size.height * 0.5),
      Offset(size.width * 0.9, size.height * 0.2),
      Offset(size.width, size.height * 0.1),
    ];

    final linePath = Path();
    linePath.moveTo(controlPoints[0].dx, controlPoints[0].dy);
    for (int i = 1; i < controlPoints.length; i++) {
      linePath.lineTo(controlPoints[i].dx, controlPoints[i].dy);
    }

    final fillPath = Path.from(linePath);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _TopVillageCard extends StatelessWidget {
  const _TopVillageCard();

  static const _villages = [
    {'name': 'Desa Wisata Penglipuran', 'percent': 0.98, 'rank': '1'},
    {'name': 'Kampung Naga', 'percent': 0.82, 'rank': '2'},
    {'name': 'Desa Sade', 'percent': 0.75, 'rank': '3'},
  ];

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Desa Wisata',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminAppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ..._villages.map((v) => _VillageRankItem(village: v)),
        ],
      ),
    );
  }
}

class _VillageRankItem extends StatelessWidget {
  final Map<String, dynamic> village;
  const _VillageRankItem({required this.village});

  @override
  Widget build(BuildContext context) {
    final percent = village['percent'] as double;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                village['name'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminAppTheme.onSurface,
                ),
              ),
              Text(
                '${(percent * 100).toInt()}%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminAppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: AdminAppTheme.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                AdminAppTheme.primary.withOpacity(0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
