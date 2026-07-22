import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/services/auth_service.dart';
import '../login_screen.dart';
import 'personal_information_screen.dart';
import 'booking_history_screen.dart';
import 'notifications_screen.dart';
import 'help_center_screen.dart';

// ─── WARNA (sesuai HTML) ───────────────────────────────────────
const _surface = Color(0xFFF7FAFE);
const _surfaceCard = Color(0xFFFFFFFF);
const _surfaceContainerLow = Color(0xFFF1F4F8);
const _surfaceContainer = Color(0xFFEBEEF2);
const _surfaceHigh = Color(0xFFE5E8EC);
const _primary = Color(0xFF00677C);
const _primaryContainer = Color(0xFF00AFD1);
const _secondaryContainer = Color(0xFFB5EBF7);
const _onSecondaryContainer = Color(0xFF366C76);
const _onSurface = Color(0xFF181C1F);
const _onSurfaceVariant = Color(0xFF3D494D);
const _outline = Color(0xFF6D797E);
const _outlineVariant = Color(0xFFBCC9CE);
const _error = Color(0xFFBA1A1A);

// Gradient header: linear-gradient(180deg, #00AFD1 0%, #00677C 100%)
const _headerGradientTop = Color(0xFF00AFD1);
const _headerGradientBottom = Color(0xFF00677C);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) return _buildNotLoggedIn(context);

    return Scaffold(
      backgroundColor: _surface,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, user, authService),
            // Geser container ke atas agar kotak informasi pribadi menempel ke header biru
            Transform.translate(
              offset: const Offset(0, -32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 0),
                  _buildSectionLabel('AKUN'),
                  _buildGroupedMenu([
                    _MenuItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Informasi Pribadi',
                      subtitle: 'Perbarui detail akun kamu',
                      onTap: () => Navigator.push(
                          context, _route(const PersonalInformationScreen())),
                    ),
                    _MenuItem(
                      icon: Icons.confirmation_number_outlined,
                      label: 'Riwayat Pemesanan',
                      subtitle: 'Lihat perjalanan kamu',
                      onTap: () => Navigator.push(
                          context, _route(const BookingHistoryScreen())),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionLabel('PREFERENSI'),
                  _buildGroupedMenu([
                    _MenuItem(
                      icon: Icons.notifications_none_rounded,
                      label: 'Notifikasi',
                      subtitle: 'Atur pemberitahuan kamu',
                      onTap: () => Navigator.push(
                          context, _route(const NotificationsScreen())),
                    ),
                    _MenuItem(
                      icon: Icons.help_outline_rounded,
                      label: 'Pusat Bantuan',
                      subtitle: 'Bantuan dan FAQ',
                      onTap: () => Navigator.push(
                          context, _route(const HelpCenterScreen())),
                    ),
                  ]),
                  const SizedBox(height: 32),
                  _buildLogoutButton(context, authService),
                  const SizedBox(height: 110),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── NOT LOGGED IN ─────────────────────────────────────────
  Widget _buildNotLoggedIn(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: _surfaceHigh,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.person_outline, size: 40, color: _outline),
            ),
            const SizedBox(height: 20),
            Text('Masuk untuk melanjutkan',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _onSurface)),
            const SizedBox(height: 8),
            Text('Akses profil dan riwayat perjalananmu',
                style:
                    GoogleFonts.plusJakartaSans(fontSize: 12, color: _outline)),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (r) => false),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Sign In',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── HEADER ────────────────────────────────────────────────
  // pt-12 pb-16 px-5 rounded-b-[40px], gradient 180deg #00AFD1 -> #00677C
  Widget _buildHeader(
      BuildContext context, dynamic user, AuthService authService) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_headerGradientTop, _headerGradientBottom],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App bar area: back button + title, settings button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Profil Saya',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 28 / 20,
                            color: Colors.white)),
                    Text(
                      'Lihat detail akun dan pengaturan kamu ✨',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          height: 16 / 12,
                          color: Colors.white.withValues(alpha: 0.80)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Settings button - w-10 h-10 rounded-xl bg-white/20
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.settings_outlined,
                    color: Colors.white, size: 24),
              ),
            ],
          ),
          // mt-6 (24px)
          const SizedBox(height: 24),

          // User info area
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar - w-20 h-20 rounded-full border-4 border-white/20
              GestureDetector(
                onTap: () => _pickProfileImage(context, authService),
                child: Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _secondaryContainer,
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                            width: 4),
                        image: _hasPhoto(user?.photoUrl)
                            ? DecorationImage(
                                image: _avatarImage(user?.photoUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _hasPhoto(user?.photoUrl)
                          ? null
                          : const Icon(Icons.person, color: _primary, size: 40),
                    ),
                    // Camera button - w-8 h-8 bg-primary-container border-2 border-white
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _primaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.photo_camera_rounded,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Name + email
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? '-',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            height: 24 / 18,
                            color: Colors.white),
                        overflow: TextOverflow.ellipsis),
                    Text(user?.email ?? '-',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            height: 20 / 14,
                            color: Colors.white.withValues(alpha: 0.90)),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── SECTION LABEL ────────────────────────────────────────
  // font-label-md uppercase tracking-wider text-on-surface-variant, mb-3 px-1
  Widget _buildSectionLabel(String label, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(21, 0, 21, 12),
      child: Text(label,
          style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: color ?? _onSurfaceVariant)),
    );
  }

  // ─── GROUPED MENU (card with dividers) ────────────────────
  // bg-surface-container-lowest rounded-xl custom-shadow
  Widget _buildGroupedMenu(List<_MenuItem> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: _surfaceCard,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF002850).withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final isLast = i == items.length - 1;
            return Column(
              children: [
                _buildMenuTile(item),
                if (!isLast)
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: _surfaceContainer,
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // p-4, icon box w-12 h-12 rounded-xl bg-surface-container-low, icon color primary-container
  Widget _buildMenuTile(_MenuItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: _primaryContainer, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.label,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 20 / 14,
                            color: _onSurface)),
                    Text(item.subtitle,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            height: 16 / 12,
                            color: _onSurfaceVariant)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: _outlineVariant, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─── LOGOUT BUTTON ────────────────────────────────────────
  // w-full mt-8 py-4 border-2 border-error/20 rounded-xl bg-error/5
  Widget _buildLogoutButton(BuildContext context, AuthService authService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: _error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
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
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: _error.withValues(alpha: 0.20), width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.logout_rounded, color: _error, size: 24),
                const SizedBox(width: 8),
                Text('Keluar Akun',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 20 / 14,
                        color: _error)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── HELPERS ──────────────────────────────────────────────
  bool _hasPhoto(String? photoUrl) => photoUrl != null && photoUrl.isNotEmpty;

  Future<void> _pickProfileImage(
      BuildContext context, AuthService authService) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 720,
      imageQuality: 75,
    );
    if (pickedFile == null) return;
    final user = authService.currentUser;
    if (user == null) return;
    await authService
        .updateCurrentUser(user.copyWith(photoUrl: pickedFile.path));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diperbarui')),
      );
    }
  }

  ImageProvider _avatarImage(String? photoUrl) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      if (photoUrl.startsWith('http')) return NetworkImage(photoUrl);
      return FileImage(File(photoUrl));
    }
    return const AssetImage('assets/images/avatar.jpg');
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
  final VoidCallback onTap;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });
}
