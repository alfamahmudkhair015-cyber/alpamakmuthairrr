import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/models/user_model.dart';
import 'package:desa_wisata/services/auth_service.dart';
import 'profile_helpers.dart';

// ─── WARNA LIGHT THEME ────────────────────────────────────────
const _surface = Color(0xFFF7F9FB);
const _surfaceCard = Color(0xFFFFFFFF);
const _surfaceHigh = Color(0xFFECEEF0);
const _primary = Color(0xFF006877);
const _primaryLight = Color(0xFFE0F4F7);
const _onSurface = Color(0xFF191C1E);
const _outline = Color(0xFF6D797C);
const _outlineVar = Color(0xFFBCC9CC);
const _error = Color(0xFFBA1A1A);

// Header tetap hijau gelap (sama dengan profile screen)
const _bgMid = Color(0xFF03312C);
const _bgHeader = Color(0xFF06463E);
const _emeraldRing1 = Color(0xFF5ED39A);
const _emeraldRing2 = Color(0xFF7EF2B1);

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});
  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  bool _editingName = false;
  bool _editingEmail = false;
  bool _editingPhone = false;
  bool _obscurePw = true;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = Provider.of<AuthService>(context).currentUser;
      if (user != null) _setUserFields(user);
    }
  }

  void _setUserFields(UserModel user) {
    _nameCtrl.text = user.name;
    _emailCtrl.text = user.email;
    _phoneCtrl.text = user.phone;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: Builder(builder: (context) {
          final authService = Provider.of<AuthService>(context);
          final user = authService.currentUser;

          if (user == null) {
            return Column(
              children: [
                _buildTopBar(context),
                const Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Silakan login terlebih dahulu untuk melihat informasi pribadi Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _outline, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          if (!_initialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && authService.currentUser != null) {
                setState(() => _setUserFields(authService.currentUser!));
              }
            });
          }

          return Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildAvatar(user),
                      const SizedBox(height: 24),
                      _buildSectionLabel('Data Diri'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            _buildEditableField(
                              label: 'Nama Lengkap',
                              controller: _nameCtrl,
                              editing: _editingName,
                              icon: Icons.person_outline_rounded,
                              onEdit: () =>
                                  setState(() => _editingName = !_editingName),
                            ),
                            const SizedBox(height: 10),
                            _buildEditableField(
                              label: 'Email',
                              controller: _emailCtrl,
                              editing: _editingEmail,
                              icon: Icons.mail_outline_rounded,
                              onEdit: () => setState(
                                  () => _editingEmail = !_editingEmail),
                            ),
                            const SizedBox(height: 10),
                            _buildEditableField(
                              label: 'No. Telepon',
                              controller: _phoneCtrl,
                              editing: _editingPhone,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              onEdit: () => setState(
                                  () => _editingPhone = !_editingPhone),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildSectionLabel('Keamanan'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildPasswordField(),
                      ),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildSaveButton(),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ─── TOP BAR ──────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F4F7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE7EAEE), width: 1),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF1E2730), size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Text('Informasi Pribadi',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E2730))),
        ],
      ),
    );
  }

  // ─── AVATAR ───────────────────────────────────────────────
  Widget _buildAvatar(UserModel user) {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _pickProfileImage(user),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE8EAED),
                border: Border.all(color: const Color(0xFFD1D5DB), width: 2),
              ),
              padding: const EdgeInsets.all(3),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _primaryLight,
                  border: Border.all(color: Colors.white, width: 2),
                  image: DecorationImage(
                    image: _avatarImage(user.photoUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _pickProfileImage(user),
            child: Text('Ganti Foto',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6D797C))),
          ),
        ],
      ),
    );
  }

  // ─── SECTION LABEL ────────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
      child: Text(label.toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _outline,
              letterSpacing: 1.4)),
    );
  }

  // ─── EDITABLE FIELD ───────────────────────────────────────
  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required bool editing,
    required IconData icon,
    required VoidCallback onEdit,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: editing
              ? _primary.withValues(alpha: 0.5)
              : _outlineVar.withValues(alpha: 0.5),
          width: editing ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF2D4356).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: editing ? _primary : _outline)),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(icon, size: 16, color: editing ? _primary : _outline),
              const SizedBox(width: 10),
              Expanded(
                child: editing
                    ? TextField(
                        controller: controller,
                        keyboardType: keyboardType,
                        autofocus: true,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _onSurface),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                    : Text(controller.text,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _onSurface)),
              ),
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: editing
                        ? _primary.withValues(alpha: 0.10)
                        : _surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    editing ? Icons.check_rounded : Icons.edit_rounded,
                    size: 16,
                    color: editing ? _primary : _outline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── PASSWORD FIELD ───────────────────────────────────────
  Widget _buildPasswordField() {
    const maskedPassword = '••••••••';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _outlineVar.withValues(alpha: 0.5), width: 1),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF2D4356).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3))
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: _outline),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Password',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: _outline)),
                const SizedBox(height: 6),
                Text(
                  maskedPassword,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _onSurface,
                      letterSpacing: _obscurePw ? 2 : 0),
                ),
              ],
            ),
          ),
          // Toggle visibility
          GestureDetector(
            onTap: () => setState(() => _obscurePw = !_obscurePw),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: _surfaceHigh, borderRadius: BorderRadius.circular(10)),
              child: Icon(
                _obscurePw
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 16,
                color: _outline,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Edit password
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  title: Text('Ubah Password',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700, color: _onSurface)),
                  content: Text(
                      'Fitur ubah password belum tersedia. Silakan masuk kembali jika ingin mengganti password.',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 13, color: _outline)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Tutup',
                          style: GoogleFonts.plusJakartaSans(
                              color: _primary, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.edit_rounded, size: 16, color: _primary),
            ),
          ),
        ],
      ),
    );
  }

  // ─── SAVE BUTTON ──────────────────────────────────────────
  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _saveProfile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: _primary.withValues(alpha: 0.30),
                blurRadius: 16,
                offset: const Offset(0, 8))
          ],
        ),
        child: Center(
          child: Text('Simpan Perubahan',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      ),
    );
  }

  // ─── SAVE LOGIC ───────────────────────────────────────────
  Future<void> _saveProfile() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    if (user == null) return;

    final updatedUser = user.copyWith(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      updatedAt: DateTime.now(),
    );

    await authService.updateCurrentUser(updatedUser);

    if (mounted) {
      setState(() {
        _editingName = false;
        _editingEmail = false;
        _editingPhone = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Perubahan berhasil disimpan!',
              style: GoogleFonts.plusJakartaSans(
                  color: Colors.white, fontWeight: FontWeight.w600)),
          backgroundColor: _primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _pickProfileImage(UserModel user) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 720,
      imageQuality: 75,
    );
    if (pickedFile == null) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    await authService
        .updateCurrentUser(user.copyWith(photoUrl: pickedFile.path));

    if (mounted) {
      setState(() {});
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
}
