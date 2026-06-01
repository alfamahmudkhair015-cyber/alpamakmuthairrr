import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/services/auth_service.dart';
import 'package:desa_wisata/utils/animations.dart';
import 'admin/admin_home_screen.dart';
import 'user/user_home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool obscurePassword = true;
  bool _isLoading = false;

  Future<void> _login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi email dan kata sandi')),
      );
      return;
    }

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final result = await authService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!mounted) return;

      if (result['success']) {
        final role = result['role'];
        if (role == 'admin') {
          navigator.pushReplacement(
            MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
          );
        } else {
          navigator.pushReplacement(
            MaterialPageRoute(builder: (_) => const UserHomeScreen()),
          );
        }
      } else {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Login gagal')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan. Silakan coba lagi.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    Colors.black.withValues(alpha: 0.15),
                    const Color(0xFF002B27).withValues(alpha: 0.88),
                    const Color(0xFF001C18),
                  ],
                ),
              ),
            ),
          ),

          /// CONTENT
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      /// LOGO
                      ScaleInAnimation(
                        duration: const Duration(milliseconds: 600),
                        child: Image.asset(
                          'assets/images/Logo/Logo.png',
                          width: 250,
                        ),
                      ),

                      /// TITLE
                      SlideInAnimation(
                        begin: const Offset(0, -0.5),
                        duration: const Duration(milliseconds: 700),
                        child: Text(
                          'Selamat Datang',
                          style: GoogleFonts.satisfy(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SlideInAnimation(
                        begin: const Offset(0, -0.5),
                        duration: const Duration(milliseconds: 800),
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'di ',
                                style: GoogleFonts.satisfy(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: 'ARUNIKA',
                                style: GoogleFonts.satisfy(
                                  color: const Color(
                                    0xFFFFB629,
                                  ),
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// EMAIL
                      SlideInAnimation(
                        begin: const Offset(-1, 0),
                        duration: const Duration(milliseconds: 800),
                        child: buildTextField(
                          controller: emailController,
                          hint: 'Email atau Nama Pengguna',
                          icon: Icons.person,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),

                      const SizedBox(height: 18),

                      /// PASSWORD
                      SlideInAnimation(
                        begin: const Offset(-1, 0),
                        duration: const Duration(milliseconds: 900),
                        child: buildTextField(
                          controller: passwordController,
                          hint: 'Kata Sandi',
                          icon: Icons.lock,
                          isPassword: true,
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// FORGOT PASSWORD
                      FadeInAnimation(
                        duration: const Duration(milliseconds: 1000),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Lupa Kata Sandi?',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF9BE53A),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      /// LOGIN BUTTON
                      ScaleInAnimation(
                        duration: const Duration(milliseconds: 700),
                        child: Container(
                          width: double.infinity,
                          height: 58,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(40),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF95D93B),
                                Color(0xFFFFB629),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF95D93B)
                                    .withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                40,
                              ),
                              onTap: _isLoading ? null : _login,
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : Text(
                                        'MASUK',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 22,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      /// REGISTER
                      FadeInAnimation(
                        duration: const Duration(milliseconds: 1100),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Belum punya akun? ',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Daftar sekarang',
                                style: GoogleFonts.poppins(
                                  color: const Color(
                                    0xFFFFB629,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      /// DIVIDER
                      FadeInAnimation(
                        duration: const Duration(milliseconds: 1000),
                        child: Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'Atau masuk dengan',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      /// SOCIAL BUTTONS
                      SlideInAnimation(
                        begin: const Offset(0, 0.5),
                        duration: const Duration(milliseconds: 1000),
                        child: Row(
                          children: [
                            Expanded(
                              child: socialButton(
                                icon: Image.asset(
                                  'assets/icons/g_logo.png',
                                  width: 24,
                                  height: 24,
                                ),
                                text: 'Google',
                                bgColor: Colors.white,
                                textColor: Colors.black87,
                                onTap: () async {
                                  final scaffoldMessenger =
                                      ScaffoldMessenger.of(context);
                                  final navigator = Navigator.of(context);
                                  setState(() => _isLoading = true);
                                  final authService = Provider.of<AuthService>(
                                      context,
                                      listen: false);
                                  final result =
                                      await authService.loginWithGoogle();
                                  if (!mounted) return;
                                  setState(() => _isLoading = false);

                                  if (result['success'] == true) {
                                    final role = result['role'];
                                    if (role == 'admin') {
                                      navigator.pushReplacement(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const AdminHomeScreen()),
                                      );
                                    } else {
                                      navigator.pushReplacement(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const UserHomeScreen()),
                                      );
                                    }
                                  } else {
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(
                                          content: Text(result['message'] ??
                                              'Login gagal')),
                                    );
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: socialButton(
                                icon: const FaIcon(
                                  FontAwesomeIcons.facebookF,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                text: 'Facebook',
                                bgColor: const Color(0xFF1877F2),
                                textColor: Colors.white,
                                onTap: () async {
                                  final scaffoldMessenger =
                                      ScaffoldMessenger.of(context);
                                  final navigator = Navigator.of(context);
                                  setState(() => _isLoading = true);
                                  final authService = Provider.of<AuthService>(
                                      context,
                                      listen: false);
                                  final result =
                                      await authService.loginWithFacebook();
                                  if (!mounted) return;
                                  setState(() => _isLoading = false);

                                  if (result['success'] == true) {
                                    final role = result['role'];
                                    if (role == 'admin') {
                                      navigator.pushReplacement(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const AdminHomeScreen()),
                                      );
                                    } else {
                                      navigator.pushReplacement(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const UserHomeScreen()),
                                      );
                                    }
                                  } else {
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(
                                          content: Text(result['message'] ??
                                              'Login gagal')),
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00FFB2).withValues(alpha: 0.08),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword ? obscurePassword : false,
        style: GoogleFonts.poppins(
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(
            icon,
            color: Colors.white,
          ),
          suffixIcon: isPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                  ),
                )
              : null,
          filled: true,
          fillColor: const Color(0xFF00C9A7).withValues(alpha: 0.08),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: Colors.white.withValues(alpha: 0.28),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(
              color: Color(0xFF9BE53A),
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  Widget socialButton({
    required Widget icon,
    required String text,
    required Color bgColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 10),
              Text(
                text,
                style: GoogleFonts.poppins(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
