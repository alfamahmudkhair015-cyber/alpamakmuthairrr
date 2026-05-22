import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:desa_wisata/utils/colors.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  final Map<String, dynamic> _stats = const {
    'totalBookings': 24,
    'totalRevenue': 1275000,
    'pending': 6,
    'confirmed': 12,
    'paid': 6,
  };

  final List<Map<String, dynamic>> _monthlyReport = const [
    {'month': 'Jan 2025', 'bookings': 8, 'revenue': 350000},
    {'month': 'Feb 2025', 'bookings': 6, 'revenue': 250000},
    {'month': 'Mar 2025', 'bookings': 10, 'revenue': 675000},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Laporan & Statistik', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laporan & Statistik', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Ringkasan data booking dan pendapatan', style: GoogleFonts.poppins(color: AppColors.grey)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Booking', _stats['totalBookings'].toString(), Icons.bookmark, AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Pendapatan', 'Rp ${NumberFormat.decimalPattern('id').format(_stats['totalRevenue'])}', Icons.attach_money, Colors.green)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatCard('Pending', _stats['pending'].toString(), Icons.pending_actions, AppColors.secondary)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Confirmed', _stats['confirmed'].toString(), Icons.check_circle, Colors.blue)),
              ],
            ),
            const SizedBox(height: 24),
            Text('Laporan Bulanan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('Bulan')),
                    DataColumn(label: Text('Booking')),
                    DataColumn(label: Text('Pendapatan')),
                  ],
                  rows: _monthlyReport.map((item) {
                    return DataRow(cells: [
                      DataCell(Text(item['month'] as String)),
                      DataCell(Text(item['bookings'].toString())),
                      DataCell(Text('Rp ${NumberFormat.decimalPattern('id').format(item['revenue'])}')),
                    ]);
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download),
              label: const Text('Export Laporan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.poppins(color: AppColors.grey, fontSize: 12)),
              const SizedBox(height: 6),
              Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
