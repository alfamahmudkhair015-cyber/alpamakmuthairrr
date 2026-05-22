import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/models/user_model.dart';
import 'package:desa_wisata/services/auth_service.dart';
import 'profile_helpers.dart';

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cb = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _emeraldB = Color(0xFF7EF2B1);
const _gold = Color(0xFFFFC857);
const _tp = Color(0xFFFFFFFF);
const _td = Color(0xFF8FA7A0);
const _tm = Color(0xFFC6D2CE);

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
      if (user != null) {
        _setUserFields(user);
      }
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
          child: Builder(builder: (context) {
            final authService = Provider.of<AuthService>(context);
            final user = authService.currentUser;

            if (user == null) {
              return Column(
                children: [
                  buildTopBar(context, 'Informasi Pribadi'),
                  const Expanded(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Silakan login atau daftar terlebih dahulu untuk melihat informasi pribadi Anda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 16),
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
                  setState(() {
                    _setUserFields(authService.currentUser!);
                  });
                }
              });
            }

            return Column(
              children: [
                buildTopBar(context, 'Informasi Pribadi'),
                Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildAvatar(),
                      buildSectionLabel('Data Diri'),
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
                      buildSectionLabel('Keamanan'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildPasswordField(),
                      ),
                      const SizedBox(height: 24),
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
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(colors: [_gold, _emerald, _gold]),
          ),
          padding: const EdgeInsets.all(2.5),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _bgLight,
              border: Border.all(color: _bgDeep, width: 2),
            ),
            child: const Icon(Icons.person_rounded, color: _emerald, size: 32),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {},
          child: Text('Ganti Foto',
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600, color: _emerald)),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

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
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: editing ? _emerald.withValues(alpha: 0.5) : _cb,
            width: editing ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, color: editing ? _emerald : _td)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(icon, size: 15, color: editing ? _emerald : _td),
              const SizedBox(width: 8),
              Expanded(
                child: editing
                    ? TextField(
                        controller: controller,
                        keyboardType: keyboardType,
                        autofocus: true,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _tp),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                    : Text(controller.text,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _tp)),
              ),
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color:
                        editing ? _emerald.withValues(alpha: 0.15) : _bgLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    editing ? Icons.check_rounded : Icons.edit_rounded,
                    size: 16,
                    color: _emerald,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cb, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, size: 15, color: _td),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Password',
                    style: GoogleFonts.poppins(fontSize: 10, color: _td)),
                const SizedBox(height: 4),
                Text(
                  _obscurePw ? '••••••••' : 'mypassword123',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600, color: _tp),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _obscurePw = !_obscurePw),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: _bgLight, borderRadius: BorderRadius.circular(10)),
              child: Icon(
                _obscurePw
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 16,
                color: _td,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: _bgLight, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.edit_rounded, size: 16, color: _emerald),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _saveProfile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_emerald, _emeraldB]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: _emerald.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8))
          ],
        ),
        child: Center(
          child: Text('Simpan Perubahan',
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w700, color: _bgDeep)),
        ),
      ),
    );
  }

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
              style: GoogleFonts.poppins(color: _bgDeep)),
          backgroundColor: _emerald,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
