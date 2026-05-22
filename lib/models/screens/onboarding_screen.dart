import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:desa_wisata/utils/colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _shimmerController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;

  int _currentPage = 0;
  bool _isAnimating = false;

  final List<Map<String, dynamic>> _pages = [
    {
      'tag': 'Destinasi Unggulan',
      'title': 'Jelajahi\nKeindahan\nNusantara',
      'subtitle':
          'Temukan pesona tersembunyi pulau-pulau eksotis dan surga bahari yang menakjubkan di seluruh penjuru Indonesia.',
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg',
      'accent': Color(0xFF00BFA5),
    },
    {
      'tag': 'Booking Mudah',
      'title': 'Pesan\nPerjalanan\nImpianmu',
      'subtitle':
          'Reservasi instan, pembayaran aman, dan konfirmasi real-time untuk setiap petualangan yang kamu rencanakan.',
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      'accent': Color(0xFF00BFA5),
    },
    {
      'tag': 'Kenangan Abadi',
      'title': 'Ciptakan\nMomen Tak\nTerlupakan',
      'subtitle':
          'Ukir kenangan indah bersama orang-orang tercinta di destinasi wisata terbaik yang tersebar di seluruh nusantara.',
      'image': 'assets/images/Pantai/Pantai Mawun.jpg',
      'accent': Color(0xFF00BFA5),
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic),
    );
    _shimmerAnimation = CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    );

    _fadeController.forward();
    _scaleController.forward();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
      _isAnimating = true;
    });
    _fadeController.reset();
    _scaleController.reset();
    _fadeController.forward();
    _scaleController.forward().then((_) {
      if (mounted) setState(() => _isAnimating = false);
    });
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final page = _pages[_currentPage];
    final accentColor = page['accent'] as Color;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ─── Background image with PageView ───
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return AnimatedScale(
                scale: index == _currentPage ? 1.0 : 1.08,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                child: Image.asset(
                  _pages[index]['image'] as String,
                  fit: BoxFit.cover,
                  width: size.width,
                  height: size.height,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[900],
                    child: const Icon(Icons.landscape,
                        color: Colors.white38, size: 80),
                  ),
                ),
              );
            },
          ),

          // ─── Multi-layer gradient overlay ───
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.25, 0.55, 1.0],
                  colors: [
                    Colors.black.withOpacity(0.15),
                    Colors.transparent,
                    Colors.black.withOpacity(0.55),
                    Colors.black.withOpacity(0.92),
                  ],
                ),
              ),
            ),
          ),

          // ─── Accent color bloom at bottom ───
          Positioned(
            bottom: -80,
            left: -60,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withOpacity(0.18),
              ),
            ),
          ),

          // ─── Top bar: Logo + Skip ───
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 28,
            right: 28,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo badge
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.2), width: 0.5),
                        ),
                        child: Text(
                          'ARUNIKA',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Skip button
                  if (_currentPage < _pages.length - 1)
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/login'),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 0.5),
                            ),
                            child: Text(
                              'Lewati',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.85),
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

          // ─── Bottom content ───
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(28, 0, 28, bottomPad + 36),
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tag pill
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: accentColor.withOpacity(0.6), width: 0.8),
                        ),
                        child: Text(
                          (page['tag'] as String).toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Title
                      Text(
                        page['title'] as String,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 46,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.1,
                          letterSpacing: -1.0,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Divider accent line
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: 48,
                        height: 3,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Subtitle
                      Text(
                        page['subtitle'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          color: Colors.white.withOpacity(0.75),
                          height: 1.7,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Bottom row: dots + button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Indicator dots
                          Expanded(
                            child: Row(
                              children: List.generate(_pages.length, (i) {
                                final isActive = i == _currentPage;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                  margin: const EdgeInsets.only(right: 8),
                                  width: isActive ? 28 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? accentColor
                                        : Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                          ),

                          // Next / Get Started button
                          GestureDetector(
                            onTap: _isAnimating ? null : _nextPage,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                    _currentPage == _pages.length - 1 ? 28 : 0,
                                vertical: 0,
                              ),
                              width:
                                  _currentPage == _pages.length - 1 ? null : 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.circular(
                                  _currentPage == _pages.length - 1 ? 18 : 30,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accentColor.withOpacity(0.45),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _currentPage == _pages.length - 1
                                    ? Text(
                                        'Mulai Sekarang',
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: 0.3,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Page progress line at very bottom ───
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              height: 2,
              width: size.width * ((_currentPage + 1) / _pages.length),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
