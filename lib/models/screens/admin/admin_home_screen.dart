import 'package:flutter/material.dart';
import '../../../themes/admin_theme.dart';
import '../../../widgets/admin/admin_shared_widgets.dart';
import 'admin_dashboard.dart';
import 'manage_desa_screen.dart';
import 'manage_tiket_screen.dart';
import 'manage_booking_screen.dart';
import 'laporan_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    AdminDashboard(),
    ManageDesaScreen(),
    ManageTiketScreen(),
    ManageBookingScreen(),
    LaporanScreen(),
  ];

  final List<String> _titles = const [
    'Dashboard',
    'Kelola Desa',
    'Kelola Tiket',
    'Kelola Booking',
    'Laporan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminAppTheme.background,
      appBar: AdminAppBar(title: _titles[_selectedIndex]),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: _screens[_selectedIndex],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AdminAppTheme.surfaceContainerLow,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AdminAppTheme.primary,
        unselectedItemColor: AdminAppTheme.onSurfaceVariant,
        selectedIconTheme: const IconThemeData(size: 28),
        unselectedIconTheme: const IconThemeData(size: 24),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_customize_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.villa_rounded),
            label: 'Desa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_num_rounded),
            label: 'Tiket',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_available_rounded),
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights_rounded),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
