import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../themes/admin_theme.dart';
import '../../../widgets/admin/admin_shared_widgets.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Welcome section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat datang kembali,',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AdminAppTheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Admin Arunika',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AdminAppTheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stats row
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.location_city,
                      iconColor: AdminAppTheme.primary,
                      iconBg: AdminAppTheme.primaryContainer.withOpacity(0.2),
                      label: 'Total Desa',
                      value: '12',
                      badge: '+2%',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.confirmation_number,
                      iconColor: AdminAppTheme.secondary,
                      iconBg: AdminAppTheme.secondaryContainer.withOpacity(0.2),
                      label: 'Tiket',
                      value: '48',
                      badge: '+5%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // More stats
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.shopping_cart,
                      iconColor: AdminAppTheme.tertiary,
                      iconBg: AdminAppTheme.tertiaryContainer.withOpacity(0.2),
                      label: 'Booking',
                      value: '156',
                      badge: '+12%',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.trending_up,
                      iconColor: AdminAppTheme.success,
                      iconBg: AdminAppTheme.success.withOpacity(0.2),
                      label: 'Pendapatan',
                      value: 'Rp 24M',
                      badge: '+8%',
                      badgeColor: AdminAppTheme.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Hero banner
              const _HeroBanner(),
              const SizedBox(height: 24),

              // Recent bookings
              const _RecentBookingsCard(),
              const SizedBox(height: 24),

              // Activity
              const _ActivityCard(),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF00677D), Color(0xFF00B4D8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AdminAppTheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -40,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Performa Minggu Ini',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Semuanya berjalan dengan baik',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '+24%',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Peningkatan booking',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Lihat Detail',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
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

class _RecentBookingsCard extends StatelessWidget {
  const _RecentBookingsCard();

  static const _bookings = [
    {
      'id': '#ARN-99231',
      'village': 'Desa Wisata Penglipuran',
      'amount': 'Rp 1.250.000',
      'status': 'Lunas',
      'paid': true,
    },
    {
      'id': '#ARN-99102',
      'village': 'Desa Adat Sade',
      'amount': 'Rp 450.000',
      'status': 'Diproses',
      'paid': false,
    },
    {
      'id': '#ARN-98754',
      'village': 'Kampung Lolai',
      'amount': 'Rp 3.100.000',
      'status': 'Lunas',
      'paid': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Booking Terbaru',
            actionLabel: 'Lihat Semua',
            onAction: () {},
          ),
          const SizedBox(height: 16),
          ..._bookings.map((b) => _BookingRow(booking: b)),
        ],
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  final Map<String, dynamic> booking;
  const _BookingRow({required this.booking});

  @override
  Widget build(BuildContext context) {
    final isPaid = booking['paid'] as bool;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminAppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isPaid
                  ? AdminAppTheme.primaryContainer.withOpacity(0.2)
                  : AdminAppTheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isPaid ? Icons.check_circle : Icons.schedule,
              color: isPaid ? AdminAppTheme.primary : AdminAppTheme.error,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking['id'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AdminAppTheme.onSurface,
                  ),
                ),
                Text(
                  booking['village'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AdminAppTheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                booking['amount'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminAppTheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              StatusBadge(
                label: booking['status'] as String,
                bg: isPaid
                    ? AdminAppTheme.primaryContainer.withOpacity(0.2)
                    : AdminAppTheme.errorContainer,
                textColor: isPaid ? AdminAppTheme.primary : AdminAppTheme.error,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard();

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aktivitas Terbaru',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminAppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          _ActivityItem(
            icon: Icons.add_circle,
            color: AdminAppTheme.primary,
            text: 'Desa Wisata baru ditambahkan',
            time: '2 jam yang lalu',
          ),
          const SizedBox(height: 12),
          _ActivityItem(
            icon: Icons.shopping_cart,
            color: AdminAppTheme.secondary,
            text: 'Booking baru dari wisatawan',
            time: '5 jam yang lalu',
          ),
          const SizedBox(height: 12),
          _ActivityItem(
            icon: Icons.receipt,
            color: AdminAppTheme.tertiary,
            text: 'Laporan bulanan tersedia',
            time: '1 hari yang lalu',
          ),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final String time;

  const _ActivityItem({
    required this.icon,
    required this.color,
    required this.text,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AdminAppTheme.onSurface,
                ),
              ),
              Text(
                time,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AdminAppTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
