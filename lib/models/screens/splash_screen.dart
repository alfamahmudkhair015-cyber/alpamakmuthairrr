import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'onboarding_screen.dart';

// ─── Warna dari Tailwind config ───────────────────────────────────────────────
class ArunikaColors {
  static const Color secondaryFixed = Color(0xFF71F8E4);
  static const Color onSecondaryFixedVariant = Color(0xFF005048);
  static const Color primary = Color(0xFF005A71);
  static const Color primaryContainer = Color(0xFF0E7490);
  static const Color surface = Color(0xFFF8F9FF);
  static const Color white = Colors.white;

  static const Color accentGreen = Color(0xFF00C853);
  static const Color accentGold = Color(0xFFCDAA6D);
  static const Color deepForest = Color(0xFF031409);
}

// ─── Splash Screen ────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controllers (dari kode utama + referensi)
  late AnimationController _logoController; // scale + opacity logo
  late AnimationController _glowController; // glow pulse (dari referensi)
  late AnimationController _loadingController; // loading bar
  late AnimationController _shimmerController; // shimmer logo
  late AnimationController _bgPulseController; // background scale pulse
  late AnimationController
      _particleController; // floating particles (dari referensi)
  late AnimationController _textController; // text fade+slide (dari referensi)

  // Animations
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _glowPulse;
  late Animation<double> _loadingAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _bgScaleAnimation;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    // Logo: elasticOut scale + fade-in (dari referensi)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Glow pulse (dari referensi, 2 detik bolak-balik)
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glowPulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Loading bar (dari kode utama, 2800 ms sesuai referensi)
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _loadingAnimation = CurvedAnimation(
      parent: _loadingController,
      curve: Curves.easeInOut,
    );

    // Shimmer pada logo (dari kode utama, repeat)
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _shimmerAnimation = _shimmerController;

    // Background subtle scale pulse (dari kode utama, 10 detik)
    _bgPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _bgScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _bgPulseController, curve: Curves.easeInOut),
    );

    // Floating particles (dari referensi, 6 detik repeat)
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // Text fade + slide (dari referensi)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    // Guard test environment (dari referensi)
    if (!WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding')) {
      _startAnimation();
    }
  }

  Future<void> _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _logoController.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _textController.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _loadingController.forward();

    _loadingController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (WidgetsBinding.instance.runtimeType
            .toString()
            .contains('TestWidgetsFlutterBinding')) return;

        Future.delayed(const Duration(milliseconds: 400), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 700),
              pageBuilder: (_, __, ___) => const OnboardingScreen(),
              transitionsBuilder: (_, anim, __, child) {
                return FadeTransition(opacity: anim, child: child);
              },
            ),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _glowController.dispose();
    _loadingController.dispose();
    _shimmerController.dispose();
    _bgPulseController.dispose();
    _particleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 768;

    return Scaffold(
      backgroundColor: ArunikaColors.deepForest,
      body: Stack(
        children: [
          // ── 1. Background Image + Overlay ──────────────────────────────
          _buildBackground(size),

          // ── 2. Floating Particles (dari referensi) ─────────────────────
          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) => CustomPaint(
              size: size,
              painter: ParticlePainter(_particleController.value),
            ),
          ),

          // ── 3. Dekorasi sudut (dari kode utama, hanya desktop) ─────────
          if (isDesktop) ...[
            _buildCornerText(text: 'EST. 2024', top: 48, left: 48),
            _buildCornerText(
                text: 'LOMBOK • BALI • RAJA AMPAT', top: 48, right: 48),
          ],

          // ── 4. Konten utama ─────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Logo area dengan glow dari referensi
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (_, child) {
                    final logoSize = isDesktop ? 192.0 : 180.0;
                    return Container(
                      width: logoSize,
                      height: logoSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: ArunikaColors.secondaryFixed
                                .withOpacity(0.3 * _glowPulse.value),
                            blurRadius: 60 * _glowPulse.value,
                            spreadRadius: 20 * _glowPulse.value,
                          ),
                        ],
                      ),
                      child: child,
                    );
                  },
                  child: _buildLogo(isDesktop),
                ),

                const SizedBox(height: 32),

                // Text: fade + slide (dari referensi) + konten dari kode utama
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: _buildBrandText(),
                  ),
                ),

                const Spacer(flex: 3),

                // Progress section (dari referensi + loading bar kode utama)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: _buildLoadingSection(),
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Background ─────────────────────────────────────────────────────────────
  Widget _buildBackground(Size size) {
    return AnimatedBuilder(
      animation: _bgScaleAnimation,
      builder: (context, child) =>
          Transform.scale(scale: _bgScaleAnimation.value, child: child),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Network image (dari kode utama)
          Image.network(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCH64YacIII5R8jgx72JDG578OPiwdn0e3YrBanlOXVYr2Tor9HMtFryJ8yJ4jf5v-WGMgPu5xO22acdxHZWtIk9a5b_OYYZpsnTCHBvQfadLuBTiHtBU5_objIT4OS0xmKhMsbdnKv-IayzTWdGxyan-NfcESwdg7qsZ-UZonV-Z3tA3UetZjR47ENn_n7vvkklGHgsK4DwdlLDF6wVroN3DcKYVY0ZzAUKB_Q2QcUwhUj3dd22_2rO_egeKtGCPgT7vOrG2GZhKks',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: ArunikaColors.deepForest),
          ),
          // Emerald gradient overlay (dari kode utama)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66005048),
                  Color(0xE6001410),
                ],
              ),
            ),
          ),
          // Warm bottom glow (dari referensi)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: size.height * 0.55,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x33C4801A),
                    Color(0x1A5C3A10),
                  ],
                ),
              ),
            ),
          ),
          // Top radial glow (dari referensi)
          Positioned(
            top: -100,
            left: size.width * 0.5 - 200,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    ArunikaColors.secondaryFixed.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Logo ────────────────────────────────────────────────────────────────────
  Widget _buildLogo(bool isDesktop) {
    final logoSize = isDesktop ? 192.0 : 180.0;

    return AnimatedBuilder(
      animation: _logoController,
      builder: (_, __) {
        return Opacity(
          opacity: _logoOpacity.value,
          child: Transform.scale(
            scale: _logoScale.value,
            // Shimmer wrapper dari kode utama
            child: _ShimmerWidget(
              animation: _shimmerAnimation,
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuAnuvW841xh4HpBu8LhRBoP7jgru1EY9G1b0QCjJZf4GdR6RHCq2KZAQ3P2QTNVH9bTywwzY691JOPh8XEOcm6cAwVjhscgqdG97AeFebQvqY0VJHRXSLbXWfbWxwX9ZwgD5myZb6NzIv5DHX-F_S3oGCK7MWbaKJSGwAyO2-SQwOSOUAZeKHpY0vVLYqK7tVb328eEl_NTXdDp3m1wDEH2hLLxOugadGbGIyswxXQc1c2Us-_hoGub-HxTfd9wYWnECwQy3q84Wawk',
                width: logoSize,
                height: logoSize,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => ArunikaLogo(size: logoSize),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Brand Text ──────────────────────────────────────────────────────────────
  Widget _buildBrandText() {
    return Column(
      children: [
        // "ARUNIKA" — font dari kode utama, Georgia fallback dari referensi
        Text(
          'ARUNIKA',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 48,
            height: 56 / 48,
            letterSpacing: 48 * 0.15,
            fontWeight: FontWeight.w700,
            color: ArunikaColors.secondaryFixed,
            shadows: [
              Shadow(
                color: ArunikaColors.secondaryFixed.withOpacity(0.4),
                blurRadius: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Divider + tagline baris (pola dari referensi)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDivider(),
            const SizedBox(width: 8),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'THE SOUL OF INDONESIAN LUXURY',
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    color: ArunikaColors.accentGold,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildDivider(),
          ],
        ),

        const SizedBox(height: 8),
        // Ornamen dari referensi
        Text(
          '❧',
          style: TextStyle(
            color: ArunikaColors.secondaryFixed,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  // ── Loading Section ─────────────────────────────────────────────────────────
  Widget _buildLoadingSection() {
    return Column(
      children: [
        // Label atas (dari referensi)
        FadeTransition(
          opacity: _textFade,
          child: Text(
            'Memulai perjalanan Anda...',
            style: TextStyle(
              fontFamily: 'Inter',
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Loading bar — gradient dari referensi + glow dari kode utama
        AnimatedBuilder(
          animation: _loadingAnimation,
          builder: (_, __) {
            return Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _loadingAnimation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF004D62), // dari kode utama (primary dark)
                          Color(0xFF71F8E4), // secondaryFixed (kode utama)
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ArunikaColors.secondaryFixed.withOpacity(0.7),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Tagline bawah (dari referensi, warna disesuaikan kode utama)
        FadeTransition(
          opacity: _textFade,
          child: Text(
            'Temukan  •  Jelajahi  •  Nikmati',
            style: TextStyle(
              fontFamily: 'Inter',
              color: ArunikaColors.secondaryFixed,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  // ── Corner Decorative Text ──────────────────────────────────────────────────
  Widget _buildCornerText({
    required String text,
    double? top,
    double? left,
    double? right,
    double? bottom,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Opacity(
        opacity: 0.3,
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 20 / 14,
            letterSpacing: -0.5,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ── Divider (dari referensi) ────────────────────────────────────────────────
  Widget _buildDivider() {
    return Container(
      width: 30,
      height: 1,
      color: ArunikaColors.accentGold.withOpacity(0.5),
    );
  }
}

// ─── Shimmer Widget (dari kode utama) ─────────────────────────────────────────
class _ShimmerWidget extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const _ShimmerWidget({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final shimmerPos = (animation.value * 3.0) - 1.5;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(shimmerPos - 0.3, 0),
              end: Alignment(shimmerPos + 0.3, 0),
              colors: [
                Colors.transparent,
                Colors.white.withOpacity(0.4),
                Colors.transparent,
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

// ─── Logo Fallback Widget (dari referensi, dipertahankan) ─────────────────────
class ArunikaLogo extends StatelessWidget {
  final double size;
  const ArunikaLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: LogoPainter()),
    );
  }
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer glowing ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF71F8E4).withOpacity(0.8),
          const Color(0xFF71F8E4).withOpacity(0.1),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius * 0.92, ringPaint);

    // Inner fill
    final innerFill = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0A3D1F).withOpacity(0.6),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.85));
    canvas.drawCircle(center, radius * 0.85, innerFill);

    _drawSwirlLeaf(canvas, center, size);
  }

  void _drawSwirlLeaf(Canvas canvas, Offset center, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF71F8E4),
          Color(0xFF4FDBC8),
          Color(0xFF005A71),
        ],
      ).createShader(
        Rect.fromCenter(
          center: center,
          width: size.width * 0.6,
          height: size.height * 0.7,
        ),
      );

    final cx = center.dx;
    final cy = center.dy;
    final s = size.width * 0.22;
    final path = Path();

    path.moveTo(cx - s * 0.5, cy + s * 1.2);
    path.cubicTo(cx - s * 1.4, cy + s * 0.4, cx - s * 1.2, cy - s * 0.6,
        cx - s * 0.1, cy - s * 1.0);
    path.cubicTo(cx + s * 0.3, cy - s * 0.5, cx + s * 0.1, cy + s * 0.5,
        cx - s * 0.5, cy + s * 1.2);

    path.moveTo(cx + s * 0.5, cy + s * 1.2);
    path.cubicTo(cx + s * 1.4, cy + s * 0.4, cx + s * 1.2, cy - s * 0.6,
        cx + s * 0.1, cy - s * 1.0);
    path.cubicTo(cx - s * 0.3, cy - s * 0.5, cx - s * 0.1, cy + s * 0.5,
        cx + s * 0.5, cy + s * 1.2);

    path.moveTo(cx - s * 0.12, cy + s * 1.3);
    path.cubicTo(cx - s * 0.05, cy + s * 0.3, cx + s * 0.05, cy - s * 0.3, cx,
        cy - s * 1.1);
    path.cubicTo(cx + s * 0.12, cy - s * 0.3, cx + s * 0.08, cy + s * 0.3,
        cx + s * 0.12, cy + s * 1.3);

    canvas.drawPath(path, paint);

    // Shimmer highlight
    final shimmerPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.25);
    final shimmer = Path();
    shimmer.moveTo(cx - s * 0.08, cy - s * 0.9);
    shimmer.cubicTo(cx + s * 0.1, cy - s * 0.7, cx + s * 0.05, cy - s * 0.2,
        cx - s * 0.05, cy + s * 0.1);
    shimmer.cubicTo(cx - s * 0.15, cy - s * 0.2, cx - s * 0.18, cy - s * 0.6,
        cx - s * 0.08, cy - s * 0.9);
    canvas.drawPath(shimmer, shimmerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Particle Painter (dari referensi, warna disesuaikan kode utama) ──────────
class ParticlePainter extends CustomPainter {
  final double progress;
  ParticlePainter(this.progress);

  static final List<_Particle> _particles = List.generate(20, (i) {
    final rand = math.Random(i * 37 + 7);
    return _Particle(
      x: rand.nextDouble(),
      y: rand.nextDouble(),
      size: rand.nextDouble() * 4 + 2,
      speed: rand.nextDouble() * 0.003 + 0.001,
      opacity: rand.nextDouble() * 0.5 + 0.2,
      phase: rand.nextDouble(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final yPos = ((p.y - (progress * p.speed * 10)) % 1.0 + 1.0) % 1.0;
      final xWave = p.x + math.sin((progress + p.phase) * math.pi * 2) * 0.03;

      final paint = Paint()
        ..color =
            const Color(0xFF71F8E4).withOpacity(p.opacity * (1 - yPos * 0.5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      final cx = xWave * size.width;
      final cy = yPos * size.height;
      final rotation = (progress + p.phase) * math.pi * 2;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rotation);

      final leafPath = Path();
      leafPath.moveTo(0, -p.size);
      leafPath.cubicTo(
          p.size * 0.8, -p.size * 0.5, p.size * 0.8, p.size * 0.5, 0, p.size);
      leafPath.cubicTo(-p.size * 0.8, p.size * 0.5, -p.size * 0.8,
          -p.size * 0.5, 0, -p.size);
      canvas.drawPath(leafPath, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter old) => old.progress != progress;
}

class _Particle {
  final double x, y, size, speed, opacity, phase;
  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.phase,
  });
}
