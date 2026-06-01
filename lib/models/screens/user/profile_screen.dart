import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/services/auth_service.dart';
import '../login_screen.dart';
import 'personal_information_screen.dart';
import 'booking_history_screen.dart';
import 'payment_methods_screen.dart';
import 'notifications_screen.dart';
import 'help_center_screen.dart';

// ─── WARNA ARUNIKA ────────────────────────────────────────────
const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cardBorder = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _emeraldBright = Color(0xFF7EF2B1);
const _gold = Color(0xFFFFC857);
const _textPrimary = Color(0xFFFFFFFF);
const _textMuted = Color(0xFFC6D2CE);
const _textDim = Color(0xFF8FA7A0);
const _error = Color(0xFFFF4757);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return _buildNotLoggedIn(context);
    }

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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(user),
              _buildStatsRow(),
              _buildSectionLabel('Akun'),
              _buildMenuSection([
                _MenuItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Informasi Pribadi',
                  subtitle: 'Perbarui detail akun kamu',
                  color: _emerald,
                  onTap: () => Navigator.push(
                      context, _route(const PersonalInformationScreen())),
                ),
                _MenuItem(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Riwayat Pemesanan',
                  subtitle: 'Lihat perjalanan kamu',
                  color: _gold,
                  onTap: () => Navigator.push(
                      context, _route(const BookingHistoryScreen())),
                ),
                _MenuItem(
                  icon: Icons.credit_card_rounded,
                  label: 'Metode Pembayaran',
                  subtitle: 'Kelola pilihan pembayaran',
                  color: const Color(0xFF38BDF8),
                  onTap: () => Navigator.push(
                      context, _route(const PaymentMethodsScreen())),
                ),
              ]),
              _buildSectionLabel('Preferensi'),
              _buildMenuSection([
                _MenuItem(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifikasi',
                  subtitle: 'Atur pemberitahuan kamu',
                  color: _gold,
                  onTap: () => Navigator.push(
                      context, _route(const NotificationsScreen())),
                ),
                _MenuItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Pusat Bantuan',
                  subtitle: 'Bantuan dan FAQ',
                  color: _emerald,
                  onTap: () =>
                      Navigator.push(context, _route(const HelpCenterScreen())),
                ),
              ]),
              const SizedBox(height: 16),
              _buildLogoutButton(context, authService),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Version 1.0.0',
                  style: GoogleFonts.poppins(fontSize: 10, color: _textDim),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  // ─── NOT LOGGED IN ─────────────────────────────────────────
  Widget _buildNotLoggedIn(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _bgLight,
                shape: BoxShape.circle,
                border: Border.all(color: _cardBorder, width: 1),
              ),
              child:
                  const Icon(Icons.person_outline, size: 36, color: _textDim),
            ),
            const SizedBox(height: 16),
            Text(
              'Masuk untuk melanjutkan',
              style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.w600, color: _textMuted),
            ),
            const SizedBox(height: 6),
            Text(
              'Akses profil dan riwayat perjalananmu',
              style: GoogleFonts.poppins(fontSize: 11, color: _textDim),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (r) => false),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 13),
                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(colors: [_emerald, _emeraldBright]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: _emerald.withValues(alpha: 0.30),
                        blurRadius: 14,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: Text(
                  'Sign In',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _bgDeep),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── HEADER ────────────────────────────────────────────────
  Widget _buildHeader(dynamic user) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_bgMid, _bgLight, Color(0xFF042E28)],
          stops: [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        border: Border(
          bottom: BorderSide(color: _cardBorder, width: 1),
        ),
      ),
      // ── Responsif: top padding pakai SafeArea + 12, horizontal 18
      padding: const EdgeInsets.fromLTRB(18, 44, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profil Saya',
                      style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _textPrimary),
                    ),
                    Text(
                      'Lihat detail akun dan pengaturan kamu ✦',
                      style: GoogleFonts.poppins(fontSize: 11, color: _textDim),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _cardBorder, width: 1),
                ),
                child: const Icon(Icons.settings_outlined,
                    color: _emerald, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ── PROFILE CARD ──────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _card.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _cardBorder, width: 1),
            ),
            child: Row(
              children: [
                // Avatar — diperkecil dari 72 → 64
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [_gold, _emerald, _gold],
                    ),
                  ),
                  padding: const EdgeInsets.all(2.5),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _bgLight,
                      border: Border.all(color: _bgDeep, width: 2),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: _emerald, size: 24),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            GoogleFonts.poppins(fontSize: 10, color: _textDim),
                      ),
                      const SizedBox(height: 10),
                      // Wallet badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: _emerald.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _cardBorder, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.account_balance_wallet_outlined,
                                color: _emerald, size: 14),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Saldo: Rp1.250.000',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _emerald),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── STATS ROW ────────────────────────────────────────────
  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: Row(
        children: [
          _buildStatCard(Icons.map_outlined, '12', 'Destinasi', _gold),
          const SizedBox(width: 8),
          _buildStatCard(Icons.bookmark_outline, '8', 'Tersimpan', _emerald),
          const SizedBox(width: 8),
          _buildStatCard(Icons.star_rounded, '4.9', 'Rating', _gold),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cardBorder, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 5),
            Text(
              val,
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _textPrimary),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 9, color: _textDim),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SECTION LABEL ────────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: _textDim,
            letterSpacing: 1.2),
      ),
    );
  }

  // ─── MENU SECTION ─────────────────────────────────────────
  Widget _buildMenuSection(List<_MenuItem> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: items
            .map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildMenuTile(item),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildMenuTile(_MenuItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
                color: _bgDeep.withValues(alpha: 0.20),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: item.color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary),
                  ),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.poppins(fontSize: 10, color: _textDim),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _textDim, size: 18),
          ],
        ),
      ),
    );
  }

  // ─── LOGOUT BUTTON ────────────────────────────────────────
  Widget _buildLogoutButton(BuildContext context, AuthService authService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GestureDetector(
        onTap: () async {
          await authService.logout();
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _error.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _error.withValues(alpha: 0.30), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout_rounded, color: _error, size: 18),
              const SizedBox(width: 8),
              Text(
                'Log Out',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w700, color: _error),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PageRoute _route(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      );
}

// ─── DATA CLASS ───────────────────────────────────────────────
class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}
