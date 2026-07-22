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
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi email dan kata sandi')),
      );
      return;
    }

    if (!RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+").hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon masukkan alamat email yang valid')),
      );
      return;
    }

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final result = await authService.login(
        email,
        password,
      );

      if (!mounted) return;

      if (result['success']) {
        final role = result['role']?.toString().trim().toLowerCase() ?? 'user';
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
    final size = MediaQuery.of(context).size;
    final isSmallPhone = size.width < 360;
    final isPhone = size.width < 600;
    final horizontalPadding = isPhone ? 18.0 : 22.0;
    final logoWidth = isPhone ? size.width * 0.45 : 250.0;
    final titleFontSize = isSmallPhone ? 28.0 : 32.0;
    final buttonFontSize = isSmallPhone ? 18.0 : 22.0;
    final bodyFontSize = isSmallPhone ? 12.0 : 14.0;
    final socialButtonHeight = isSmallPhone ? 48.0 : 54.0;
    final inputVerticalPadding = isSmallPhone ? 14.0 : 18.0;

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
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      /// LOGO
                      ScaleInAnimation(
                        duration: const Duration(milliseconds: 600),
                        child: Image.asset(
                          'assets/images/Logo/Logo.png',
                          width: logoWidth,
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
                            fontSize: titleFontSize,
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
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: 'ARUNIKA',
                                style: GoogleFonts.satisfy(
                                  color: const Color(
                                    0xFFFFB629,
                                  ),
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: isSmallPhone ? 10 : 12),

                      /// EMAIL
                      SlideInAnimation(
                        begin: const Offset(-1, 0),
                        duration: const Duration(milliseconds: 800),
                        child: buildTextField(
                          controller: emailController,
                          hint: 'Email',
                          icon: Icons.person,
                          keyboardType: TextInputType.emailAddress,
                          verticalPadding: inputVerticalPadding,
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
                          verticalPadding: inputVerticalPadding,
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
                              fontSize: bodyFontSize,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: isSmallPhone ? 18 : 22),

                      /// LOGIN BUTTON
                      ScaleInAnimation(
                        duration: const Duration(milliseconds: 700),
                        child: Container(
                          width: double.infinity,
                          height: socialButtonHeight,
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
                                          fontSize: buttonFontSize,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: isSmallPhone ? 18 : 25),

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
                                fontSize: bodyFontSize,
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
                                  fontSize: bodyFontSize,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: isSmallPhone ? 18 : 25),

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
                                  fontSize: isSmallPhone ? 11 : 12,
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

                      SizedBox(height: isSmallPhone ? 18 : 22),

                      /// SOCIAL BUTTONS
                      SlideInAnimation(
                        begin: const Offset(0, 0.5),
                        duration: const Duration(milliseconds: 1000),
                        child: Row(
                          children: [
                            Expanded(
                              child: socialButton(
                                height: socialButtonHeight,
                                textSize: bodyFontSize,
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
                                    final role = result['role']
                                            ?.toString()
                                            .trim()
                                            .toLowerCase() ??
                                        'user';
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
                                height: socialButtonHeight,
                                textSize: bodyFontSize,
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
                                    final role = result['role']
                                            ?.toString()
                                            .trim()
                                            .toLowerCase() ??
                                        'user';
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
    double verticalPadding = 18.0,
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
          contentPadding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: verticalPadding,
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
    double height = 54.0,
    double textSize = 14.0,
  }) {
    return Container(
      height: height,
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
                  fontSize: textSize,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
