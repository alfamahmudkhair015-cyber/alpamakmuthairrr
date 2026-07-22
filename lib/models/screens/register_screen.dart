import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  final _adminCodeController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeTerms = false;
  bool _registerAsAdmin = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _adminCodeController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_usernameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mohon isi semua kolom',
          ),
        ),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kata sandi tidak cocok',
          ),
        ),
      );
      return;
    }

    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kata sandi minimal 6 karakter',
          ),
        ),
      );
      return;
    }

    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Anda harus menyetujui syarat dan ketentuan',
          ),
        ),
      );
      return;
    }

    if (_registerAsAdmin && _adminCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mohon isi kode admin',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(
        context,
        listen: false,
      );

      final result = await authService.register(
        name: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _registerAsAdmin ? roleAdmin : roleUser,
        adminCode: _adminCodeController.text.trim(),
      );

      if (!mounted) return;

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _registerAsAdmin
                  ? 'Pendaftaran admin berhasil! Silakan login.'
                  : 'Pendaftaran berhasil! Silakan login.',
            ),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
        );
      } else {
        final String message = result['message'] ?? 'Pendaftaran gagal';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
          ),
        );

        if (message.toLowerCase().contains('already registered') ||
            message.toLowerCase().contains('sudah terdaftar') ||
            message.toLowerCase().contains('email sudah terdaftar')) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const LoginScreen(),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Terjadi kesalahan. Silakan coba lagi.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallPhone = size.width < 360;
    final isPhone = size.width < 600;
    final horizontalPadding = isPhone ? 16.0 : 18.0;
    final verticalPadding = isSmallPhone ? 8.0 : 10.0;
    final logoWidth = isPhone ? size.width * 0.3 : 140.0;
    final titleFontSize = isSmallPhone ? 16.0 : 18.0;
    final subtitleFontSize = isSmallPhone ? 24.0 : 30.0;
    final fieldSpacing = isSmallPhone ? 12.0 : 14.0;
    final formPadding = isSmallPhone ? 14.0 : 18.0;
    final fieldVerticalPadding = isSmallPhone ? 14.0 : 16.0;
    final buttonHeight = isSmallPhone ? 50.0 : 56.0;
    final buttonFontSize = isSmallPhone ? 20.0 : 22.0;
    final labelFontSize = isSmallPhone ? 13.0 : 14.0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          /// BACKGROUND
          Positioned.fill(
            child: Image.asset(
              'assets/images/Pantai/untuk login.jpg',
              fit: BoxFit.cover,
            ),
          ),

          /// OVERLAY
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    const Color(
                      0xFF003B34,
                    ).withOpacity(0.92),
                    const Color(
                      0xFF001A17,
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// CONTENT
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Column(
                children: [
                  /// BACK BUTTON
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: isSmallPhone ? 38 : 42,
                      height: isSmallPhone ? 38 : 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(
                          0.9,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(
                          context,
                        ),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),

                  /// LOGO
                  Image.asset(
                    'assets/images/Logo/Logo.png',
                    width: logoWidth,
                  ),

                  /// TITLE
                  Text(
                    'Gabung dan Jelajahi',
                    style: GoogleFonts.satisfy(
                      color: Colors.white,
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Text(
                    'Keindahan Lombok',
                    style: GoogleFonts.satisfy(
                      color: const Color(
                        0xFFFFB629,
                      ),
                      fontSize: subtitleFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  /// FORM AND BOTTOM IN ONE SCREEN
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                        /// FORM
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(
                            formPadding,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              28,
                            ),
                            color: Colors.white.withOpacity(
                              0.18,
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(
                                0.25,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  0.2,
                                ),
                                blurRadius: 25,
                                offset: const Offset(
                                  0,
                                  10,
                                ),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              28,
                            ),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 12,
                                sigmaY: 12,
                              ),
                              child: Column(
                                children: [
                                  buildTextField(
                                    controller: _usernameController,
                                    hint: 'Nama Pengguna',
                                    icon: Icons.person,
                                    verticalPadding: fieldVerticalPadding,
                                  ),
                                  SizedBox(
                                    height: fieldSpacing,
                                  ),
                                  buildTextField(
                                    controller: _emailController,
                                    hint: 'Email',
                                    icon: Icons.email,
                                    verticalPadding: fieldVerticalPadding,
                                  ),
                                  SizedBox(
                                    height: fieldSpacing,
                                  ),
                                  buildTextField(
                                    controller: _passwordController,
                                    hint: 'Kata Sandi',
                                    icon: Icons.lock,
                                    isPassword: true,
                                    verticalPadding: fieldVerticalPadding,
                                  ),
                                  SizedBox(
                                    height: fieldSpacing,
                                  ),
                                  buildTextField(
                                    controller: _confirmPasswordController,
                                    hint: 'Konfirmasi Kata Sandi',
                                    icon: Icons.lock,
                                    isPassword: true,
                                    isConfirm: true,
                                    verticalPadding: fieldVerticalPadding,
                                  ),
                                  SizedBox(
                                    height: isSmallPhone ? 6 : 8,
                                  ),
                                  SwitchListTile(
                                    value: _registerAsAdmin,
                                    onChanged: (value) {
                                      setState(() {
                                        _registerAsAdmin = value;
                                        if (!value) {
                                          _adminCodeController.clear();
                                        }
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    activeColor: const Color(0xFFFFB629),
                                    title: Text(
                                      'Daftar sebagai admin',
                                      style: GoogleFonts.poppins(
                                        color: Colors.black87,
                                        fontSize: labelFontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (_registerAsAdmin) ...[
                                    SizedBox(
                                      height: fieldSpacing,
                                    ),
                                    buildTextField(
                                      controller: _adminCodeController,
                                      hint: 'Kode Admin',
                                      icon: Icons.admin_panel_settings,
                                      verticalPadding: fieldVerticalPadding,
                                    ),
                                  ],
                                  SizedBox(
                                    height: isSmallPhone ? 6 : 8,
                                  ),

                                  /// CHECKBOX
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: _agreeTerms,
                                        onChanged: (
                                          value,
                                        ) {
                                          setState(
                                            () {
                                              _agreeTerms = value ?? false;
                                            },
                                          );
                                        },
                                        activeColor: const Color.fromARGB(
                                            255, 211, 121, 17),
                                      ),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: 'Saya menyetujui ',
                                                style: GoogleFonts.poppins(
                                                  color: Colors.black87,
                                                  fontSize: labelFontSize,
                                                ),
                                              ),
                                              TextSpan(
                                                text: 'Syarat dan Ketentuan',
                                                style: GoogleFonts.poppins(
                                                  color: const Color(
                                                    0xFFFFB629,
                                                  ),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: labelFontSize,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: fieldSpacing,
                                  ),

                                  /// BUTTON
                                  Container(
                                    width: double.infinity,
                                    height: buttonHeight,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        40,
                                      ),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(
                                            0xFF95D93B,
                                          ),
                                          Color(
                                            0xFF00A7C9,
                                          ),
                                          Color(
                                            0xFFFFB629,
                                          ),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF95D93B,
                                          ).withOpacity(
                                            0.4,
                                          ),
                                          blurRadius: 20,
                                          offset: const Offset(
                                            0,
                                            8,
                                          ),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(
                                          40,
                                        ),
                                        onTap: _isLoading ? null : _register,
                                        child: Center(
                                          child: _isLoading
                                              ? const SizedBox(
                                                  width: 24,
                                                  height: 24,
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
                                                    fontSize: buttonFontSize,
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
                        SizedBox(height: isSmallPhone ? 12 : 15),

                        /// LOGIN
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Sudah punya akun? ',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: labelFontSize,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(
                                context,
                              ),
                              child: Text(
                                'Masuk',
                                style: GoogleFonts.poppins(
                                  color: const Color(
                                    0xFFFFB629,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontSize: labelFontSize,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: isSmallPhone ? 6 : 8,
                        ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isConfirm = false,
    double verticalPadding = 16.0,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword
          ? (isConfirm ? _obscureConfirmPassword : _obscurePassword)
          : false,
      style: GoogleFonts.poppins(
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          color: Colors.black54,
        ),
        prefixIcon: Icon(
          icon,
          color: const Color(0xFF6A9C97),
        ),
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
                  (isConfirm ? _obscureConfirmPassword : _obscurePassword)
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.88),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            18,
          ),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            18,
          ),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            18,
          ),
          borderSide: const BorderSide(
            color: Color(0xFF95D93B),
            width: 2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18,
          vertical: verticalPadding,
        ),
      ),
    );
  }
}
