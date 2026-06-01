import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeTerms = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _register() async {
    if (_usernameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackBar('Mohon isi semua kolom');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('Kata sandi tidak cocok');
      return;
    }
    if (_passwordController.text.length < 6) {
      _showSnackBar('Kata sandi minimal 6 karakter');
      return;
    }
    if (!_agreeTerms) {
      _showSnackBar('Anda harus menyetujui syarat dan ketentuan');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final result = await authService.register(
        name: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        _showSnackBar('Pendaftaran berhasil! Silakan login.');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        final String message = result['message'] ?? 'Pendaftaran gagal';
        _showSnackBar(message);

        if (message.toLowerCase().contains('already registered') ||
            message.toLowerCase().contains('sudah terdaftar') ||
            message.toLowerCase().contains('email sudah terdaftar')) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Terjadi kesalahan. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Realme 13: ~393 dp lebar, ~851 dp tinggi (20:9)
    final size = MediaQuery.of(context).size;
    final double screenW = size.width;
    final double screenH = size.height;

    // Padding keyboard-aware
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      // true agar konten naik saat keyboard muncul
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── BACKGROUND ──────────────────────────────────────────
          Positioned.fill(
            child: Image.asset(
              'assets/images/Pantai/untuk login.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // ── OVERLAY GRADIENT ────────────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(0, 0, 0, 0.10),
                    Color.fromRGBO(0, 59, 52, 0.92),
                    Color(0xFF001A17),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),

          // ── CONTENT ─────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              // padding bawah mengikuti keyboard
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: bottomInset + 12,
              ),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                // minimal setinggi sisa layar agar konten tidak "mengambang"
                constraints: BoxConstraints(
                  minHeight: screenH -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom -
                      22, // top+bottom padding konten
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── BACK BUTTON ────────────────────────────
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _CircleButton(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 17,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      SizedBox(height: screenH * 0), // ~13 dp

                      // ── LOGO ───────────────────────────────────
                      Center(
                        child: SizedBox(
                          // 48% lebar layar — pas di 393 dp → ~188 dp
                          width: screenW * 170,
                          child: Image.asset(
                            'assets/images/Logo/Logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      SizedBox(height: screenH * 0), // ~9 dp

                      // ── JUDUL ──────────────────────────────────
                      Text(
                        'Gabung dan Jelajahi',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.satisfy(
                          color: Colors.white,
                          // skala font terhadap tinggi layar
                          fontSize: screenH * 0.022, // ~19 dp
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Keindahan Lombok',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.satisfy(
                          color: const Color(0xFFFFB629),
                          fontSize: screenH * 0.036, // ~31 dp
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: screenH * 0.018), // ~15 dp

                      // ── FORM CARD ──────────────────────────────
                      // ClipRRect di luar agar BackdropFilter bekerja
                      ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenW * 0.038, // ~15 dp
                              vertical: screenH * 0.018, // ~15 dp
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              color: const Color.fromRGBO(255, 255, 255, 0.11),
                              border: Border.all(
                                color:
                                    const Color.fromRGBO(255, 255, 255, 0.28),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(0, 0, 0, 0.18),
                                  blurRadius: 24,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildTextField(
                                  controller: _usernameController,
                                  hint: 'Nama Pengguna',
                                  icon: Icons.person_outline,
                                  screenH: screenH,
                                ),
                                SizedBox(height: screenH * 0.010),
                                _buildTextField(
                                  controller: _emailController,
                                  hint: 'Email',
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  screenH: screenH,
                                ),
                                SizedBox(height: screenH * 0.010),
                                _buildTextField(
                                  controller: _phoneController,
                                  hint: 'Telepon (opsional)',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  screenH: screenH,
                                ),
                                SizedBox(height: screenH * 0.010),
                                _buildTextField(
                                  controller: _passwordController,
                                  hint: 'Kata Sandi',
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  screenH: screenH,
                                ),
                                SizedBox(height: screenH * 0.010),
                                _buildTextField(
                                  controller: _confirmPasswordController,
                                  hint: 'Konfirmasi Kata Sandi',
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  isConfirm: true,
                                  screenH: screenH,
                                ),
                                SizedBox(height: screenH * 0.008),

                                // ── CHECKBOX TERMS ──────────────
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 36,
                                      height: 36,
                                      child: Checkbox(
                                        value: _agreeTerms,
                                        visualDensity: VisualDensity.compact,
                                        onChanged: (v) => setState(
                                            () => _agreeTerms = v ?? false),
                                        activeColor: const Color(0xFFD37911),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'Saya menyetujui ',
                                              style: GoogleFonts.poppins(
                                                color: Colors.black87,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                            TextSpan(
                                              text: 'Syarat dan Ketentuan',
                                              style: GoogleFonts.poppins(
                                                color: const Color(0xFFFFB629),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: screenH * 0.014),

                                // ── TOMBOL DAFTAR ────────────────
                                SizedBox(
                                  height: screenH * 0.063, // ~54 dp
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(40),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF95D93B),
                                          Color(0xFFFFB629),
                                        ],
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color.fromRGBO(
                                              149, 217, 59, 0.38),
                                          blurRadius: 18,
                                          offset: Offset(0, 7),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(40),
                                        onTap: _isLoading ? null : _register,
                                        child: Center(
                                          child: _isLoading
                                              ? const SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2.5,
                                                  ),
                                                )
                                              : Text(
                                                  'DAFTAR',
                                                  style: GoogleFonts.poppins(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: screenH *
                                                        0.024, // ~20 dp
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: screenH * 0.016),

                      // ── LINK LOGIN ─────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Sudah punya akun? ',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              'Masuk',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFFFB629),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: screenH * 0.010),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required double screenH,
    bool isPassword = false,
    bool isConfirm = false,
    TextInputType? keyboardType,
  }) {
    final bool obscure = isPassword
        ? (isConfirm ? _obscureConfirmPassword : _obscurePassword)
        : false;

    // Tinggi field proporsional: ~52 dp di layar 851 dp
    final double fieldFontSize = screenH * 0.018; // ~15 dp
    final double vertPad = screenH * 0.016; // ~14 dp

    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(
        color: Colors.black87,
        fontSize: fieldFontSize,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          color: Colors.black45,
          fontSize: fieldFontSize,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF6A9C97), size: 20),
        suffixIcon: isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    if (isConfirm) {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    } else {
                      _obscurePassword = !_obscurePassword;
                    }
                  });
                },
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                  size: 20,
                ),
              )
            : null,
        filled: true,
        fillColor: const Color.fromRGBO(255, 255, 255, 0.88),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color.fromRGBO(255, 255, 255, 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFF95D93B),
            width: 2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: vertPad,
        ),
      ),
    );
  }
}

/// Tombol bulat dengan ripple effect
class _CircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _CircleButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withAlpha(230),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(child: child),
        ),
      ),
    );
  }
}
