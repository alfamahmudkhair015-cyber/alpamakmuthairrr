import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ArunikaApp());
}

// ─── Palette (dari Tailwind config HTML baru) ─────────────────────────────────
class ArunikaColors {
  // Surface
  static const Color surface = Color(0xFF101415); // background utama
  static const Color surfaceContainerLow = Color(0xFF0B0F10); // card bawah
  static const Color surfaceContainerHigh = Color(0xFF272A2C); // track progress

  // Primary (sage green)
  static const Color primary = Color(0xFFA7CFC0); // hijau sage utama
  static const Color primaryFixed = Color(0xFFC2EBDC); // ujung terang
  static const Color primaryFixedDim = Color(0xFFA7CFC0);
  static const Color primaryContainer = Color(0xFF022C22); // gelap

  // Secondary (kuning/amber — untuk bunga & aksen)
  static const Color secondary = Color(0xFFFFE083); // kuning warm
  static const Color secondaryContainer = Color(0xFFEEC200);

  // On colors (teks)
  static const Color onSurface = Color(0xFFE0E3E5); // teks utama
  static const Color onSurfaceVariant =
      Color(0xFFC1C8C4); // teks sekunder/muted

  // Partikel (dipertahankan dari kode sebelumnya)
  static const Color forest = Color(0xFF1F6B42);
  static const Color sageMint = Color(0xFF9ECFB0);

  // Corner text (dipertahankan dari kode sebelumnya)
  static const Color ivory = Color(0xFFECE6D8);
}

// ─── App ──────────────────────────────────────────────────────────────────────
class ArunikaApp extends StatelessWidget {
  const ArunikaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arunika | Luxury Travel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'Plus Jakarta Sans'),
      home: const SplashScreen(),
    );
  }
}

// ─── Splash Screen ────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Controllers ──
  late AnimationController _progressCtrl;
  late AnimationController _fadeCtrl;
  late AnimationController _cardCtrl;
  late AnimationController _brandCtrl; // fade-up brand name (delay-1)
  late AnimationController _dividerCtrl; // fade-up divider    (delay-2)
  late AnimationController _taglineCtrl; // fade-up tagline    (delay-3)
  late AnimationController
      _bgPulseCtrl; // slow zoom bg       (dari kode sebelumnya)
  late AnimationController
      _particleCtrl; // partikel daun      (dari kode sebelumnya)
  late AnimationController
      _shimCtrl; // shimmer logo       (dari kode sebelumnya)
  late AnimationController _breathCtrl; // breathing logo     (dari HTML baru)
  late AnimationController _glowCtrl; // soft-glow ambient  (dari HTML baru)

  // ── Animations ──
  late Animation<double> _progressAnim;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardFade;
  late Animation<double> _brandFade;
  late Animation<Offset> _brandSlide;
  late Animation<double> _dividerFade;
  late Animation<Offset> _dividerSlide;
  late Animation<double> _taglineFade;
  late Animation<Offset> _taglineSlide;
  late Animation<double> _bgScale; // dari kode sebelumnya
  late Animation<double> _shimAnim; // dari kode sebelumnya
  late Animation<double> _breathY; // naik-turun logo
  late Animation<double> _breathScale; // scale logo bernapas
  late Animation<double> _glowOpacity; // soft glow ambient
  late Animation<double> _glowScale; // soft glow scale

  bool _prefetched = false;
  static const String _bgUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBtOM0LrDgSxSoM8vj7ZlhGMQhJO_jih8HrZQOvV1rlOkbMstP1YT37CZJq4b35SpnwsDvCkwzog4DUhFLrInAcdNlSmpL2h3SUtea82Rjrl75Sc3dwgjQ8e6rnCO8YrSlqlauQHKxL-hmWVPdLOEvVUpccfxAGlP8kRx1-ZmitATNQBezekar05P3D7ZCA0Whb8aTlROxNd1sVWZ-hHi1yQ6eipZItYJtQKGuGD83g_uo74JofoL9pMEKooC63M5SGzVliC8TMoeOl';

  // URL onboarding (dipertahankan dari kode sebelumnya)
  static const List<String> _onboardingUrls = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuAOoj3tcj14ROfIWMF3Z6aPl_XCOQT7_6jo2eOOSg_xLnORHiGTL7KLLrhSL3t4facgGb3uGgpy-13WSV7Mx0ZWxUn7bNGDHlWuH5KYGLj6HPGi71augFskEKReDDGLwv9SiW76dop99uZZh1wI47qChgZcHTHzuOkZD9nmklEKOwXhvY9YFgJ1NS70IcKRhl0bzpfBR8jzDSAsQz_E09d6Pod-6rkJ1PXvP6dPxesAkdS1vmqpn0_Jmjpv08cS0cMIukqxv4zQpTsr',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuDETKdIgZ_KgdAvwX2awrUCW_-jYEfsEhUu9IBYCGDGFaC5hsNq6KMaVK_gRUGV1Xd5Yx8KiIOZiqP-Ej7eQPMv7xA69iq-hLWIYK6O2dfvbIoIehsrSv9KHb9Nb90fWbHPET8WLhptEyJ7vgwnE5gSe11X_XFR3uQELiH8OCze6hzznwN0H_GcHR1axWAZWepGdDTduUJ4xPiT7Ue7BblsyhTeBn4B8cotVxMcC5k5FbWIjYoCPMy9ytNQejsUPCsZn2BOh09vFw5z',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCwgwU-uwO00DejEDpVYK8N8lBxaphw6aM8zss4FEpWeDGhphStdKXOCRPYSmY5jwhtKlcif7TIXOY4hKwZJ4JpglvddoyHzUyezGTtooy6NLeigIS43cZuEHiyrEUjP74g_JokSrmtvG0Eo7FwcoII6ZfO_mzHSr0Hr9l8Gm5RvycgCmjKFUfpTmHheLPPaubwM5kZbfAW7JNglfIhXjboai2I8HRzfRXYB75KFncHo-DC_QhqjkAa1mBvmAvYGLEbPIHdKVLwZ9bk',
  ];

  @override
  void initState() {
    super.initState();

    // Progress bar
    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000));
    _progressAnim =
        CurvedAnimation(parent: _progressCtrl, curve: Curves.easeInOut);

    // Background fade-in
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);

    // Card bawah slide naik
    _cardCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));
    _cardFade = CurvedAnimation(parent: _cardCtrl, curve: Curves.easeIn);

    // Brand name — fade-up (delay-1 = 0.3s seperti HTML)
    _brandCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _brandFade = CurvedAnimation(parent: _brandCtrl, curve: Curves.easeIn);
    _brandSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _brandCtrl, curve: Curves.easeOutCubic));

    // Divider — fade-up (delay-2 = 0.6s)
    _dividerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _dividerFade = CurvedAnimation(parent: _dividerCtrl, curve: Curves.easeIn);
    _dividerSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _dividerCtrl, curve: Curves.easeOutCubic));

    // Tagline — fade-up (delay-3 = 0.9s)
    _taglineCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _taglineFade = CurvedAnimation(parent: _taglineCtrl, curve: Curves.easeIn);
    _taglineSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _taglineCtrl, curve: Curves.easeOutCubic));

    // Background slow zoom (dari kode sebelumnya)
    _bgPulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 16))
          ..repeat(reverse: true);
    _bgScale = Tween<double>(begin: 1.0, end: 1.03).animate(
        CurvedAnimation(parent: _bgPulseCtrl, curve: Curves.easeInOut));

    // Partikel daun (dari kode sebelumnya)
    _particleCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat();

    // Shimmer logo (dari kode sebelumnya)
    _shimCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat();
    _shimAnim = _shimCtrl;

    // Breathing logo — dari HTML: translateY(-8px) + scale(1.02), 8s cycle
    _breathCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _breathY = Tween<double>(begin: 0.0, end: -8.0)
        .animate(CurvedAnimation(parent: _breathCtrl, curve: Curves.easeInOut));
    _breathScale = Tween<double>(begin: 1.0, end: 1.02)
        .animate(CurvedAnimation(parent: _breathCtrl, curve: Curves.easeInOut));

    // Soft glow ambient — dari HTML: opacity 0.4→0.7, scale 1→1.15, 6s cycle
    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat(reverse: true);
    _glowOpacity = Tween<double>(begin: 0.4, end: 0.7)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
    _glowScale = Tween<double>(begin: 1.0, end: 1.15)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefetched) {
      _prefetched = true;
      // Tunggu foto background selesai load, BARU mulai animasi
      // Ini mencegah layar hijau di awal
      if (!WidgetsBinding.instance.runtimeType
          .toString()
          .contains('TestWidgetsFlutterBinding')) {
        _loadBgThenStart();
      }
    }
  }

  Future<void> _loadBgThenStart() async {
    // Download foto background dulu sebelum apapun dimulai
    // Timeout 4 detik — kalau gagal/lambat, lanjut saja
    try {
      await precacheImage(const NetworkImage(_bgUrl), context)
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      // Gagal load atau timeout — lanjut dengan placeholder gradient
    }
    if (!mounted) return;

    // Precache onboarding images di background (tidak perlu ditunggu)
    for (final u in _onboardingUrls) {
      precacheImage(NetworkImage(u), context);
    }

    // Baru mulai urutan animasi
    _startSequence();
  }

  Future<void> _startSequence() async {
    // Background muncul
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _fadeCtrl.forward();

    // Brand name — delay-1 (300ms dari HTML)
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _brandCtrl.forward();

    // Divider — delay-2 (300ms berikutnya)
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _dividerCtrl.forward();

    // Tagline — delay-3
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _taglineCtrl.forward();

    // Card bawah — delay-4
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _cardCtrl.forward();

    // Progress bar mulai setelah card muncul
    // (HTML: setTimeout 1800ms = semua animasi selesai dulu)
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _progressCtrl.forward();

    _progressCtrl.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      if (WidgetsBinding.instance.runtimeType
          .toString()
          .contains('TestWidgetsFlutterBinding')) return;

      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (_, __, ___) => const OnboardingScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _fadeCtrl.dispose();
    _cardCtrl.dispose();
    _brandCtrl.dispose();
    _dividerCtrl.dispose();
    _taglineCtrl.dispose();
    _bgPulseCtrl.dispose();
    _particleCtrl.dispose();
    _shimCtrl.dispose();
    _breathCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 768; // dari kode sebelumnya

    return Scaffold(
      backgroundColor: ArunikaColors.surface,
      body: Stack(
        children: [
          // ── Background foto + slow zoom (dari kode sebelumnya) ──
          _buildBackground(size),

          // ── Partikel daun (dari kode sebelumnya) ──
          AnimatedBuilder(
            animation: _particleCtrl,
            builder: (_, __) => CustomPaint(
              size: size,
              painter: ParticlePainter(_particleCtrl.value),
            ),
          ),

          // ── Corner text desktop (dari kode sebelumnya) ──
          if (isDesktop) ...[
            _cornerText('EST. 2024', top: 48, left: 48),
            _cornerText('LOMBOK • BALI • RAJA AMPAT', top: 48, right: 48),
          ],

          // ── Konten utama ──
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildBrandSection(isDesktop)),
              _buildBottomCard(),
            ],
          ),
        ],
      ),
    );
  }

  // ── Background ─────────────────────────────────────────────────────────────
  Widget _buildBackground(Size size) {
    return AnimatedBuilder(
      animation: _bgScale,
      builder: (_, child) =>
          Transform.scale(scale: _bgScale.value, child: child),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Placeholder gradient — nampil LANGSUNG sebelum foto selesai download
          // Warna mirip foto alam hijau gelap supaya transisi tidak terasa
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.2),
                radius: 1.3,
                colors: [
                  Color(0xFF1C3D2A), // forest hijau tengah
                  Color(0xFF0D2418), // gelap tepi
                  Color(0xFF060E09), // near-black sudut
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // Foto — frameBuilder memberikan crossfade halus saat foto siap
          Image.network(
            _bgUrl,
            fit: BoxFit.cover,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              // Sudah di-cache atau sync — tampil langsung tanpa animasi
              if (wasSynchronouslyLoaded || frame != null) return child;
              // Masih loading — sembunyikan dulu, placeholder yang terlihat
              return AnimatedOpacity(
                opacity: frame == null ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeIn,
                child: child,
              );
            },
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          // Overlay gradient dari HTML
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x33022C22), // 20% opacity atas
                  Color(0xB3022C22), // 70% opacity bawah
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Brand Section (tengah layar) ───────────────────────────────────────────
  Widget _buildBrandSection(bool isDesktop) {
    final logoSize = isDesktop ? 192.0 : 144.0; // w-36 md:w-48

    return SafeArea(
      child: Center(
        // Breathing animation — seluruh grup logo+brand
        child: AnimatedBuilder(
          animation: _breathCtrl,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, _breathY.value),
            child: Transform.scale(scale: _breathScale.value, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Logo + ambient glow ──
              SizedBox(
                width: logoSize + 60,
                height: logoSize + 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Soft glow di belakang logo
                    AnimatedBuilder(
                      animation: _glowCtrl,
                      builder: (_, __) => Opacity(
                        opacity: _glowOpacity.value,
                        child: Transform.scale(
                          scale: _glowScale.value,
                          child: Container(
                            width: logoSize + 40,
                            height: logoSize + 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  ArunikaColors.primary.withOpacity(0.35),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Logo dengan shimmer (dari kode sebelumnya)
                    _ShimmerWidget(
                      animation: _shimAnim,
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Image.asset(
                          'assets/images/Logo/Logo.png',
                          width: logoSize,
                          height: logoSize,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _FallbackLogo(size: logoSize),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Brand name — Cinzel, letter-spacing 0.6em ──
              FadeTransition(
                opacity: _brandFade,
                child: SlideTransition(
                  position: _brandSlide,
                  child: const Text(
                    'Arunika',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 38 * 0.6 / 10, // ~0.6em
                      shadows: [
                        Shadow(
                          color: Color(0x4D000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Divider: garis — ❀ — garis ──
              FadeTransition(
                opacity: _dividerFade,
                child: SlideTransition(
                  position: _dividerSlide,
                  child: SizedBox(
                    width: 160,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 0.5,
                            color: ArunikaColors.primary.withOpacity(0.4),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            '❀',
                            style: TextStyle(
                              color: ArunikaColors.secondary,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 0.5,
                            color: ArunikaColors.primary.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Tagline ──
              FadeTransition(
                opacity: _taglineFade,
                child: SlideTransition(
                  position: _taglineSlide,
                  child: Text(
                    'THE SOUL OF INDONESIAN LUXURY',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: ArunikaColors.primary.withOpacity(0.9),
                      letterSpacing: 10 * 0.15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bottom Card (dark, bukan putih) ───────────────────────────────────────
  // Dari HTML: bg-surface-container-lowest/95 + bottom-curve-premium
  // bottom-curve-premium = border-radius elliptis, bukan rounded biasa
  Widget _buildBottomCard() {
    return SlideTransition(
      position: _cardSlide,
      child: FadeTransition(
        opacity: _cardFade,
        child: ClipPath(
          clipper: _TopCurveClipper(),
          child: Container(
            width: double.infinity,
            // surface-container-lowest = #0B0F10, opacity 95%
            color: ArunikaColors.surfaceContainerLow.withOpacity(0.95),
            padding: const EdgeInsets.fromLTRB(40, 36, 40, 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Teks loading — on-surface-variant, uppercase, tracking 0.2em
                Text(
                  'MEMULAI PERJALANAN ANDA',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    color: ArunikaColors.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 11 * 0.2,
                  ),
                ),

                const SizedBox(height: 20),

                // Progress bar — h-1.5 (6px), gradient primary-container→primary→primary-fixed-dim
                AnimatedBuilder(
                  animation: _progressAnim,
                  builder: (_, __) {
                    final pct = _progressAnim.value;
                    return Column(
                      children: [
                        // Pakai LayoutBuilder agar lebar fill bisa dihitung secara eksplisit
                        // — menghindari masalah FractionallySizedBox di dalam ClipRRect
                        LayoutBuilder(
                          builder: (_, constraints) {
                            final trackW = constraints.maxWidth.isInfinite
                                ? 280.0
                                : constraints.maxWidth.clamp(0.0, 280.0);
                            final fillW = (trackW * pct).clamp(0.0, trackW);
                            return SizedBox(
                              width: trackW,
                              height: 6,
                              child: Stack(
                                children: [
                                  // Track
                                  Container(
                                    width: trackW,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: ArunikaColors.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                  // Fill — lebar eksplisit, tidak pakai FractionallySizedBox
                                  AnimatedContainer(
                                    duration: Duration.zero,
                                    width: fillW,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(99),
                                      gradient: const LinearGradient(
                                        colors: [
                                          ArunikaColors.primaryContainer,
                                          ArunikaColors.primary,
                                          ArunikaColors.primaryFixedDim,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ArunikaColors.primary
                                              .withOpacity(0.55),
                                          blurRadius: 12,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 14),

                        // Persentase: primary + primary/60
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${(pct * 100).round()}',
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                color: ArunikaColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '%',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                color: ArunikaColors.primary.withOpacity(0.6),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _cornerText(String text,
      {double? top, double? left, double? right, double? bottom}) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Opacity(
        opacity: 0.22,
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 10,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w400,
            color: ArunikaColors.ivory,
          ),
        ),
      ),
    );
  }
}

// ─── Clipper kurva atas card (bottom-curve-premium dari HTML) ─────────────────
// HTML: border-top-left-radius: 100% 40px; border-top-right-radius: 100% 40px
// Ini adalah elliptical radius — kurva dangkal & lebar, bukan rounded biasa
class _TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const curveHeight = 40.0;
    final path = Path()
      ..moveTo(0, curveHeight)
      ..quadraticBezierTo(size.width / 2, 0, size.width, curveHeight)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> _) => false;
}

// ─── Shimmer Widget (dari kode sebelumnya) ────────────────────────────────────
class _ShimmerWidget extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;
  const _ShimmerWidget({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final p = (animation.value * 2.0) - 1.2;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (b) => LinearGradient(
            begin: Alignment(p - 0.18, -0.3),
            end: Alignment(p + 0.18, 0.3),
            colors: [
              Colors.transparent,
              Colors.white.withOpacity(0.15),
              Colors.transparent,
            ],
          ).createShader(b),
          child: child,
        );
      },
    );
  }
}

// ─── Fallback Logo (dari kode sebelumnya) ─────────────────────────────────────
class _FallbackLogo extends StatelessWidget {
  final double size;
  const _FallbackLogo({required this.size});

  @override
  Widget build(BuildContext context) => SizedBox(
      width: size, height: size, child: CustomPaint(painter: _LogoPainter()));
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    canvas.drawCircle(
        c,
        r * 0.93,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = Colors.white.withOpacity(0.35));

    final cx = c.dx, cy = c.dy, s = size.width * 0.20;

    final grad = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF6EE7B7), Color(0xFF10B981), Color(0xFF064E3B)],
      stops: [0.0, 0.45, 1.0],
    ).createShader(Rect.fromCenter(
        center: c, width: size.width * 0.5, height: size.height * 0.65));

    canvas.drawPath(
      Path()
        ..moveTo(cx - s * 0.5, cy + s * 1.2)
        ..cubicTo(cx - s * 1.35, cy + s * 0.4, cx - s * 1.15, cy - s * 0.6,
            cx - s * 0.1, cy - s * 1.0)
        ..cubicTo(cx + s * 0.3, cy - s * 0.5, cx + s * 0.1, cy + s * 0.5,
            cx - s * 0.5, cy + s * 1.2)
        ..moveTo(cx + s * 0.5, cy + s * 1.2)
        ..cubicTo(cx + s * 1.35, cy + s * 0.4, cx + s * 1.15, cy - s * 0.6,
            cx + s * 0.1, cy - s * 1.0)
        ..cubicTo(cx - s * 0.3, cy - s * 0.5, cx - s * 0.1, cy + s * 0.5,
            cx + s * 0.5, cy + s * 1.2)
        ..moveTo(cx - s * 0.08, cy + s * 1.3)
        ..cubicTo(cx - s * 0.03, cy + s * 0.3, cx + s * 0.03, cy - s * 0.3, cx,
            cy - s * 1.1)
        ..cubicTo(cx + s * 0.08, cy - s * 0.3, cx + s * 0.06, cy + s * 0.3,
            cx + s * 0.08, cy + s * 1.3),
      Paint()
        ..style = PaintingStyle.fill
        ..shader = grad,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ─── Particle Painter (dari kode sebelumnya, tanpa blur) ──────────────────────
class ParticlePainter extends CustomPainter {
  final double progress;
  ParticlePainter(this.progress);

  static final List<_Particle> _pts = List.generate(14, (i) {
    final r = math.Random(i * 41 + 13);
    return _Particle(
      x: r.nextDouble(),
      y: r.nextDouble(),
      size: r.nextDouble() * 2.2 + 1.0,
      speed: r.nextDouble() * 0.0015 + 0.0007,
      opacity: r.nextDouble() * 0.14 + 0.04,
      phase: r.nextDouble(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _pts) {
      final y = ((p.y - progress * p.speed * 10) % 1.0 + 1.0) % 1.0;
      final x = p.x + math.sin((progress + p.phase) * math.pi * 2) * 0.012;

      final color = Color.lerp(
        ArunikaColors.forest,
        ArunikaColors.sageMint,
        p.phase,
      )!
          .withOpacity(p.opacity * (1.0 - y * 0.5));

      canvas.save();
      canvas.translate(x * size.width, y * size.height);
      canvas.rotate((progress + p.phase) * math.pi * 2);

      canvas.drawPath(
        Path()
          ..moveTo(0, -p.size)
          ..cubicTo(p.size * 0.7, -p.size * 0.5, p.size * 0.7, p.size * 0.5, 0,
              p.size)
          ..cubicTo(-p.size * 0.7, p.size * 0.5, -p.size * 0.7, -p.size * 0.5,
              0, -p.size),
        Paint()..color = color,
      );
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
