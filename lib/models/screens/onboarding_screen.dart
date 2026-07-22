import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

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

class ArunikaColors {
  static const Color background = Color(0xFF064E3B);
  static const Color primaryContainer = Color(0xFF043F31);
  static const Color primary = Color(0xFF0A7A59);

  // Tombol hijau
  static const Color btnStart = Color(0xFF0A7A59);
  static const Color btnEnd = Color(0xFF064E3B);
  static const Color onBtn = Color(0xFFFFFFFF);

  // Aksen & dots
  static const Color dotActive = Color(0xFF2FBF9A);

  // Badge
  static const Color badgeBg = Color(0xFF0D6B50);
  static const Color badgeText = Color(0xFF2FBF9A);

  // Teks
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xCCFFFFFF);
}

class _Slide {
  final String imageUrl;
  final String title;
  final String subtitle;
  final String badge;
  final String btnLabel;

  const _Slide({
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.badge,
    this.btnLabel = 'Next',
  });
}

const List<_Slide> _slides = [
  _Slide(
    imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuAOoj3tcj14ROfIWMF3Z6aPl_XCOQT7_6jo2eOOSg_xLnORHiGTL7KLLrhSL3t4facgGb3uGgpy-13WSV7Mx0ZWxUn7bNGDHlWuH5KYGLj6HPGi71augFskEKReDDGLwv9SiW76dop99uZZh1wI47qChgZcHTHzuOkZD9nmklEKOwXhvY9YFgJ1NS70IcKRhl0bzpfBR8jzDSAsQz_E09d6Pod-6rkJ1PXvP6dPxesAkdS1vmqpn0_Jmjpv08cS0cMIukqxv4zQpTsr',
    title: 'Petualangan Eksklusif',
    subtitle:
        'Rasakan pengalaman mendaki yang tak terlupakan di salah satu gunung terindah di Indonesia dengan layanan premium kami.',
    badge: 'Adventure',
  ),
  _Slide(
    imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuDETKdIgZ_KgdAvwX2awrUCW_-jYEfsEhUu9IBYCGDGFaC5hsNq6KMaVK_gRUGV1Xd5Yx8KiIOZiqP-Ej7eQPMv7xA69iq-hLWIYK6O2dfvbIoIehsrSv9KHb9Nb90fWbHPET8WLhptEyJ7vgwnE5gSe11X_XFR3uQELiH8OCze6hzznwN0H_GcHR1axWAZWepGdDTduUJ4xPiT7Ue7BblsyhTeBn4B8cotVxMcC5k5FbWIjYoCPMy9ytNQejsUPCsZn2BOh09vFw5z',
    title: 'Warisan Budaya',
    subtitle:
        'Selami kekayaan tradisi lokal dan kearifan budaya Sasak yang autentik dalam kenyamanan kemewahan modern.',
    badge: 'Culture',
  ),
  _Slide(
    imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuCwgwU-uwO00DejEDpVYK8N8lBxaphw6aM8zss4FEpWeDGhphStdKXOCRPYSmY5jwhtKlcif7TIXOY4hKwZJ4JpglvddoyHzUyezGTtooy6NLeigIS43cZuEHiyrEUjP74g_JokSrmtvG0Eo7FwcoII6ZfO_mzHSr0Hr9l8Gm5RvycgCmjKFUfpTmHheLPPaubwM5kZbfAW7JNglfIhXjboai2I8HRzfRXYB75KFncHo-DC_QhqjkAa1mBvmAvYGLEbPIHdKVLwZ9bk',
    title: 'Surga Tersembunyi',
    subtitle:
        'Jelajahi keindahan alam Lombok yang belum terjamah, mulai dari pantai berpasir putih hingga perbukitan hijau yang mempesona.',
    badge: 'Discovery',
    btnLabel: 'Get Started',
  ),
];

class ArunikaApp extends StatelessWidget {
  const ArunikaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arunika',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          surface: ArunikaColors.background,
          primary: ArunikaColors.primary,
        ),
        useMaterial3: true,
      ),
      home: const OnboardingScreen(),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _fadeCtrl;
  late final AnimationController _scaleCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  int _currentPage = 0;
  bool _btnPressed = false;
  bool _imagesPrefetched = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.97, end: 1.0).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeOutCubic),
    );

    _fadeCtrl.forward();
    _scaleCtrl.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeCtrl.dispose();
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPrefetched) {
      for (final s in _slides) {
        precacheImage(NetworkImage(s.imageUrl), context);
      }
      _imagesPrefetched = true;
    }
  }

  void _onPageChanged(int index) {
    if (!mounted) return;
    setState(() => _currentPage = index);
    _fadeCtrl.reset();
    _scaleCtrl.reset();
    _fadeCtrl.forward();
    _scaleCtrl.forward();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final isLast = _currentPage == _slides.length - 1;
    final slide = _slides[_currentPage];

    return Scaffold(
      backgroundColor: ArunikaColors.background,
      body: Stack(
        children: [
          // ── 1. Background PageView ─────────────────────────────────────────
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _slides.length,
            itemBuilder: (_, index) => Image.network(
              _slides[index].imageUrl,
              fit: BoxFit.cover,
              width: size.width,
              height: size.height,
              errorBuilder: (_, __, ___) => Container(
                color: ArunikaColors.primaryContainer,
                child: const Icon(Icons.landscape_outlined,
                    color: Colors.white24, size: 80),
              ),
            ),
          ),

          // ── 2. Gradient overlay — hanya di bawah ──────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.40, 0.65, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    ArunikaColors.background.withOpacity(0.80),
                    ArunikaColors.background.withOpacity(0.98),
                  ],
                ),
              ),
            ),
          ),

          // ── 3. Top bar ─────────────────────────────────────────────────────
          Positioned(
            top: topPad + 10,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Arunika',
                  style: GoogleFonts.nunito(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                if (!isLast)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pageController.animateToPage(
                      _slides.length - 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 4),
                      child: Text(
                        'Skip',
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.78),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── 4. Bottom content ──────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, bottomPad + 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: ArunikaColors.badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          slide.badge,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ArunikaColors.badgeText,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Judul
                      Text(
                        slide.title,
                        style: GoogleFonts.dmSans(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: ArunikaColors.textPrimary,
                          height: 1.15,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Subtitle
                      Text(
                        slide.subtitle,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          color: ArunikaColors.textSecondary,
                          height: 1.60,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Tombol hijau full-width pill
                      GestureDetector(
                        onTapDown: (_) => setState(() => _btnPressed = true),
                        onTapUp: (_) {
                          setState(() => _btnPressed = false);
                          _nextPage();
                        },
                        onTapCancel: () => setState(() => _btnPressed = false),
                        child: AnimatedScale(
                          scale: _btnPressed ? 0.975 : 1.0,
                          duration: const Duration(milliseconds: 60),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 100),
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _btnPressed
                                    ? [
                                        ArunikaColors.btnEnd,
                                        ArunikaColors.btnStart,
                                      ]
                                    : [
                                        ArunikaColors.btnStart,
                                        ArunikaColors.btnEnd,
                                      ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      ArunikaColors.btnStart.withOpacity(0.45),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  slide.btnLabel,
                                  style: GoogleFonts.nunito(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: ArunikaColors.onBtn,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isLast
                                      ? Icons.explore_outlined
                                      : Icons.arrow_forward_rounded,
                                  color: ArunikaColors.onBtn,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Dot indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 24 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? ArunikaColors.dotActive
                                  : Colors.white.withOpacity(0.30),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── 5. Progress line bottom edge ───────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOutCubic,
              height: 2,
              width: size.width * ((_currentPage + 1) / _slides.length),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    ArunikaColors.btnStart,
                    ArunikaColors.btnEnd,
                  ],
                ),
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
