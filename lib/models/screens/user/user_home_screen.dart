import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:desa_wisata/services/auth_service.dart';
import 'desa_detail_screen.dart';
import 'profile_screen.dart';
import 'booking_screen.dart';

// ─── WARNA DARK GREEN ARUNIKA ──────────────────────────────────
const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cardBorder = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _emeraldBright = Color(0xFF7EF2B1);
const _emeraldDeep = Color(0xFF3CBF8A);
const _gold = Color(0xFFFFC857);
const _goldDeep = Color(0xFFE6A817);
const _navy = Color(0xFF021E1C);
const _bg = Color(0xFF021E1C);
const _textPrimary = Color(0xFFFFFFFF);
const _textMuted = Color(0xFFC6D2CE);
const _textDim = Color(0xFF8FA7A0);

// ═══════════════════════════════════════════════════════════════
// USER HOME SCREEN
// ═══════════════════════════════════════════════════════════════
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});
  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeContent(),
    DiscoverScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      extendBody: false,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgMid, _bgDeep, Color(0xFF011412)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: _screens[_selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: _LuxuryBottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

// ─── BOTTOM NAV ────────────────────────────────────────────────
class _LuxuryBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const _LuxuryBottomNav({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final height = mq.size.height;
    final horizontalPadding = width * 0.05;
    final bottomPadding = mq.padding.bottom + 8;
    final navHeight = (height * 0.09).clamp(56.0, 90.0);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            horizontalPadding, 0, horizontalPadding, bottomPadding),
        child: Container(
          height: navHeight,
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _cardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.30),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                  selected: selectedIndex,
                  onTap: onTap,
                  navHeight: navHeight,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.explore_rounded,
                  label: 'Discover',
                  index: 1,
                  selected: selectedIndex,
                  onTap: onTap,
                  navHeight: navHeight,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  index: 2,
                  selected: selectedIndex,
                  onTap: onTap,
                  navHeight: navHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── NAV ITEM ──────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index, selected;
  final ValueChanged<int> onTap;
  final double navHeight;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.selected,
    required this.onTap,
    required this.navHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == selected;
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final iconSize = (navHeight * 0.32).clamp(18.0, 28.0);
    final labelFontSize = (width * 0.028).clamp(10.0, 14.0);

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: navHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: iconSize * 2.1,
              height: iconSize * 1.4,
              decoration: BoxDecoration(
                color:
                    isActive ? _emerald.withOpacity(0.18) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: isActive ? _emerald : _textDim,
              ),
            ),
            SizedBox(height: navHeight * 0.04),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: labelFontSize,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? _emerald : _textDim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// HOME CONTENT
// ═══════════════════════════════════════════════════════════════
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});
  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent>
    with TickerProviderStateMixin {
  late final ErrorWidgetBuilder _oldErrorWidgetBuilder;
  String _selectedCategory = 'Semua';
  int _bannerPage = 0;
  final PageController _pageController = PageController();
  Timer? _autoScrollTimer;

  VideoPlayerController? _heroVideoController;

  late AnimationController _entranceCtrl;
  late AnimationController _shimmerCtrl;

  final List<Map<String, dynamic>> _destinations = [
    {
      'id': '1',
      'name': 'Pantai Kuta',
      'location': 'Lombok Tengah',
      'price': 35000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'category': 'Pantai'
    },
    {
      'id': '4',
      'name': 'Gunung Rinjani',
      'location': 'Lombok Utara',
      'price': 150000,
      'rating': 4.9,
      'image': 'assets/images/Gunung/Gunung Rinjani.jpg',
      'category': 'Gunung'
    },
    {
      'id': '10',
      'name': 'Gili Trawangan',
      'location': 'Lombok Utara',
      'price': 75000,
      'rating': 4.8,
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg',
      'category': 'Gili'
    },
    {
      'id': '6',
      'name': 'Desa Adat Sade',
      'location': 'Lombok Tengah',
      'price': 25000,
      'rating': 4.7,
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'category': 'Budaya'
    },
    {
      'id': '2',
      'name': 'Pantai Senggigi',
      'location': 'Lombok Barat',
      'price': 25000,
      'rating': 4.7,
      'image': 'assets/images/Pantai/Pantai Senggigi.jpg',
      'category': 'Pantai'
    },
    {
      'id': '8',
      'name': 'Air Terjun Sendang',
      'location': 'Lombok Utara',
      'price': 30000,
      'rating': 4.7,
      'image': 'assets/images/Air Terjun/Air Terjun Sendang Gile.jpg',
      'category': 'Air Terjun'
    },
  ];

  final List<Map<String, dynamic>> _recommendations = [
    {
      'id': 'kelingking',
      'name': 'Pantai Kelingking',
      'location': 'Nusa Penida, Lombok',
      'price': 250000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      'badge': 'Populer'
    },
    {
      'id': 'mawun',
      'name': 'Pantai Mawun',
      'location': 'Lombok Tengah',
      'price': 30000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Mawun.jpg',
      'badge': 'Trending'
    },
    {
      'id': 'rinjani',
      'name': 'Gunung Rinjani',
      'location': 'Lombok Utara',
      'price': 150000,
      'rating': 4.9,
      'image': 'assets/images/Gunung/Gunung Rinjani.jpg',
      'badge': 'Top Rated'
    },
    {
      'id': 'gili_air',
      'name': 'Gili Air',
      'location': 'Lombok Utara',
      'price': 65000,
      'rating': 4.9,
      'image': 'assets/images/Gili/Gili Air.jpg',
      'badge': 'Favorit'
    },
  ];

  List<Map<String, dynamic>> get _popularFiltered => _selectedCategory ==
          'Semua'
      ? _destinations
      : _destinations.where((d) => d['category'] == _selectedCategory).toList();

  final _categories = [
    {'label': 'Pantai', 'value': 'Pantai', 'icon': Icons.beach_access},
    {'label': 'Gunung', 'value': 'Gunung', 'icon': Icons.terrain},
    {'label': 'Budaya', 'value': 'Budaya', 'icon': Icons.account_balance},
    {
      'label': 'Air Terjun',
      'value': 'Air Terjun',
      'icon': Icons.waterfall_chart
    },
    {'label': 'Semua', 'value': 'Semua', 'icon': Icons.map_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _oldErrorWidgetBuilder = ErrorWidget.builder;
    ErrorWidget.builder = (FlutterErrorDetails details) {
      debugPrint('HomeContent ErrorWidget: ${details.exceptionAsString()}');
      return Container(
        color: _card,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.error_outline, size: 36, color: Colors.red),
            SizedBox(height: 8),
            Text('Terjadi kesalahan di tampilan. Coba lagi.',
                style: TextStyle(color: _textMuted)),
          ],
        ),
      );
    };
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _shimmerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
    _entranceCtrl.forward();
    _startAutoScroll();
    _initHeroVideo();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_bannerPage + 1) % _recommendations.length;
      _pageController.animateToPage(next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    _entranceCtrl.dispose();
    _shimmerCtrl.dispose();
    _heroVideoController?.dispose();
    ErrorWidget.builder = _oldErrorWidgetBuilder;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final userName = authService.currentUser?.name ?? 'Traveler';
    final mq = MediaQuery.of(context);
    final screenHeight = mq.size.height;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.015),
            _buildHeader(userName),
            const SizedBox(height: 16),
            _buildCategories(),
            const SizedBox(height: 18),
            _buildHeroBanner(),
            const SizedBox(height: 24),
            _buildSectionHeader('Popular di Lombok', 'Lihat semua'),
            const SizedBox(height: 12),
            _buildPopularCards(),
            const SizedBox(height: 24),
            _buildSectionHeader('Rekomendasi untukmu', 'Lihat semua'),
            const SizedBox(height: 12),
            _buildRecommendations(),
            const SizedBox(height: 10),
            _buildDotIndicators(),
            // Bottom spacing = nav bar height + extra padding
            SizedBox(height: screenHeight * 0.13),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String userName) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.05),
      child: Row(
        children: [
          const _GoldRingAvatar(),
          SizedBox(width: width * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang,',
                  style: GoogleFonts.poppins(
                    fontSize: (width * 0.03).clamp(11.0, 13.0),
                    color: _textDim,
                  ),
                ),
                RichText(
                  text: TextSpan(children: [
                    TextSpan(
                      text: 'Gabung ',
                      style: GoogleFonts.poppins(
                        fontSize: (width * 0.042).clamp(15.0, 19.0),
                        fontWeight: FontWeight.w800,
                        color: _emeraldDeep,
                      ),
                    ),
                    TextSpan(
                      text: 'ARUNIKA',
                      style: GoogleFonts.poppins(
                        fontSize: (width * 0.042).clamp(15.0, 19.0),
                        fontWeight: FontWeight.w800,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: [_emerald, _emeraldBright],
                          ).createShader(const Rect.fromLTWH(0, 0, 130, 30)),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 2),
                Text(
                  'Jelajahi keindahan Lombok ✦',
                  style: GoogleFonts.poppins(
                    fontSize: (width * 0.027).clamp(10.0, 12.0),
                    color: _textDim,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const _AnimatedBell(),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.05),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.03,
          vertical: width * 0.03,
        ),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: _bgDeep.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: _categories
                .map((cat) => Padding(
                      padding: EdgeInsets.only(right: width * 0.035),
                      child: _buildCategoryItem(cat['icon'] as IconData,
                          cat['label'] as String, cat['value'] as String),
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(IconData icon, String label, String value) {
    final isSelected = _selectedCategory == value;
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final iconBoxSize = (width * 0.13).clamp(44.0, 58.0);
    final iconSize = (iconBoxSize * 0.42).clamp(18.0, 24.0);
    final fontSize = (width * 0.025).clamp(9.0, 12.0);

    return GestureDetector(
      onTap: () {
        try {
          setState(() => _selectedCategory = value);
        } catch (e, st) {
          debugPrint('Category tap error: $e\n$st');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Terjadi kesalahan saat memilih kategori')));
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconBoxSize,
            height: iconBoxSize,
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_emerald, _emeraldBright])
                  : null,
              color: isSelected ? null : _bgLight,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: _emerald.withOpacity(0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      )
                    ]
                  : [],
            ),
            child: Icon(icon,
                size: iconSize, color: isSelected ? _bgDeep : _textDim),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: isSelected ? _emerald : _textDim,
            ),
          ),
        ],
      ),
    );
  }

  // ── VIDEO HERO BANNER ─────────────────────────────────────────
  Future<void> _initHeroVideo() async {
    const assetPath = 'assets/images/Wisata Lombok.mp4';
    debugPrint(
        '🎬 [Hero Video] Starting initialization with asset: $assetPath');

    VideoPlayerController? controller;
    try {
      controller = VideoPlayerController.asset(assetPath);
      await controller.initialize().timeout(const Duration(seconds: 10));

      if (!controller.value.isInitialized) {
        throw Exception('Controller not initialized after await');
      }

      await controller.setLooping(true);
      await controller.setVolume(0);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() => _heroVideoController = controller);
      await controller.play();
      debugPrint('🎬 [Hero Video] ✅ Asset playback started successfully!');
    } catch (e, st) {
      debugPrint('❌ [Hero Video] Asset init failed: $e\n$st');
      await controller?.dispose();
      await _initHeroVideoFallback(assetPath);
    }
  }

  Future<void> _initHeroVideoFallback(String assetPath) async {
    try {
      final data =
          await rootBundle.load(assetPath).timeout(const Duration(seconds: 10));
      final bytes = data.buffer.asUint8List();
      final tmpFile = File('${Directory.systemTemp.path}/desa_hero.mp4');
      await tmpFile.writeAsBytes(bytes, flush: true);

      final controller = VideoPlayerController.file(tmpFile);
      await controller.initialize().timeout(const Duration(seconds: 15));
      await controller.setLooping(true);
      await controller.setVolume(0);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() => _heroVideoController = controller);
      await controller.play();
      debugPrint('🎬 [Hero Video Fallback] ✅ File playback started!');
    } catch (e, st) {
      debugPrint('❌ [Hero Video Fallback] File init failed: $e\n$st');
    }
  }

  Widget _buildHeroBanner() {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final height = mq.size.height;
    // Responsif: sekitar 23% tinggi layar, min 160, max 240
    final bannerHeight = (height * 0.23).clamp(160.0, 240.0);

    final ctrl = _heroVideoController;
    final videoReady =
        ctrl != null && ctrl.value.isInitialized && !ctrl.value.hasError;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Container(
        height: bannerHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: _bgDeep.withOpacity(0.50),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: videoReady
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: ctrl.value.size.width,
                    height: ctrl.value.size.height,
                    child: VideoPlayer(ctrl),
                  ),
                )
              : Image.asset(
                  'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: _bgLight,
                    child: const Center(
                      child: Icon(Icons.play_circle_outline,
                          color: Colors.white38, size: 48),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String action) {
    final width = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: (width * 0.042).clamp(14.0, 18.0),
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: _emerald.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _cardBorder, width: 1),
            ),
            child: Text(
              '$action  ›',
              style: GoogleFonts.poppins(
                fontSize: (width * 0.029).clamp(10.0, 13.0),
                fontWeight: FontWeight.w700,
                color: _emerald,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularCards() {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final height = mq.size.height;
    // Kartu responsif: ~28% lebar layar, tidak lebih dari 140
    final cardWidth = (width * 0.28).clamp(110.0, 140.0);
    final listHeight = (height * 0.22).clamp(160.0, 200.0);

    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        padding: EdgeInsets.only(left: width * 0.04, top: 6, bottom: 6),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _popularFiltered.length,
        itemBuilder: (context, index) {
          final item = _popularFiltered[index];
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 400 + index * 80),
            curve: Curves.easeOutBack,
            builder: (_, value, child) => Transform.scale(
              scale: value,
              child: Opacity(opacity: value.clamp(0, 1), child: child),
            ),
            child: _LuxuryPopularCard(
              item: item,
              cardWidth: cardWidth,
              onTap: () {
                try {
                  Navigator.push(
                    context,
                    _pageRoute(DesaDetailScreen(
                      desaId: item['id'].toString(),
                      desaData: {
                        'nama': item['name'],
                        'lokasi': item['location'],
                        'harga_tiket': item['price'],
                        'rating': item['rating'],
                        'image_url': item['image'],
                        'deskripsi': 'Nikmati pemandangan di ${item['name']}.',
                        'jam_buka': '08:00 - 18:00',
                      },
                    )),
                  );
                } catch (e, st) {
                  debugPrint('Navigator push error: $e\n$st');
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Gagal membuka detail')));
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecommendations() {
    final height = MediaQuery.of(context).size.height;
    final recHeight = (height * 0.25).clamp(190.0, 230.0);

    return SizedBox(
      height: recHeight,
      child: PageView.builder(
        controller: _pageController,
        itemCount: _recommendations.length,
        onPageChanged: (i) => setState(() => _bannerPage = i),
        itemBuilder: (context, index) {
          final rec = _recommendations[index];
          final width = MediaQuery.of(context).size.width;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.05),
            child: _LuxuryRecCard(item: rec),
          );
        },
      ),
    );
  }

  Widget _buildDotIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_recommendations.length, (i) {
        final isActive = i == _bannerPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(colors: [_emerald, _gold])
                : null,
            color: isActive ? null : _bgLight,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  PageRoute _pageRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0.05, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
      );
}

// ─── GOLD RING AVATAR ──────────────────────────────────────────
class _GoldRingAvatar extends StatefulWidget {
  const _GoldRingAvatar();

  @override
  State<_GoldRingAvatar> createState() => _GoldRingAvatarState();
}

class _GoldRingAvatarState extends State<_GoldRingAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final avatarSize = (width * 0.14).clamp(48.0, 64.0);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Container(
        width: avatarSize,
        height: avatarSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            startAngle: 0,
            endAngle: math.pi * 2,
            transform: GradientRotation(_ctrl.value * math.pi * 2),
            colors: const [_gold, _emerald, _gold],
          ),
        ),
        padding: const EdgeInsets.all(2.5),
        child: child,
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _bgDeep, width: 2),
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/avatar.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: _bgLight,
              child: const Icon(Icons.person, color: Colors.white, size: 26),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── ANIMATED BELL ─────────────────────────────────────────────
class _AnimatedBell extends StatefulWidget {
  const _AnimatedBell();

  @override
  State<_AnimatedBell> createState() => _AnimatedBellState();
}

class _AnimatedBellState extends State<_AnimatedBell>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _shakeAnim;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.15), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.15, end: -0.15), weight: 50),
      TweenSequenceItem(tween: Tween(begin: -0.15, end: 0.0), weight: 25),
    ]).animate(_ctrl);
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) _ctrl.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final btnSize = (width * 0.115).clamp(42.0, 52.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: btnSize,
          height: btnSize,
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: _bgDeep.withOpacity(0.3),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: _shakeAnim,
            builder: (_, child) =>
                Transform.rotate(angle: _shakeAnim.value, child: child),
            child: const Icon(Icons.notifications_none_rounded,
                color: _textMuted, size: 22),
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _gold,
              shape: BoxShape.circle,
              border: Border.all(color: _card, width: 2),
              boxShadow: [
                BoxShadow(color: _gold.withOpacity(0.5), blurRadius: 6)
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── LUXURY POPULAR CARD ───────────────────────────────────────
class _LuxuryPopularCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final double cardWidth;

  const _LuxuryPopularCard({
    required this.item,
    required this.onTap,
    required this.cardWidth,
  });

  @override
  State<_LuxuryPopularCard> createState() => _LuxuryPopularCardState();
}

class _LuxuryPopularCardState extends State<_LuxuryPopularCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 120),
        lowerBound: 0.93,
        upperBound: 1.0)
      ..value = 1.0;
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTapDown: (_) => _pressCtrl.reverse(),
      onTapUp: (_) {
        _pressCtrl.forward();
        try {
          widget.onTap();
        } catch (e, st) {
          debugPrint('Popular card onTap error: $e\n$st');
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Gagal membuka detail destinasi')));
        }
      },
      onTapCancel: () => _pressCtrl.forward(),
      child: ScaleTransition(
        scale: _pressCtrl,
        child: Container(
          width: widget.cardWidth,
          margin: EdgeInsets.only(right: width * 0.025),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _bgDeep.withOpacity(0.40),
                blurRadius: 18,
                offset: const Offset(6, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    widget.item['image'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: _card,
                      child: const Center(
                          child:
                              Icon(Icons.broken_image, color: Colors.white24)),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          _bgDeep.withOpacity(0.88),
                        ],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      gradient:
                          const LinearGradient(colors: [_gold, _goldDeep]),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: _gold.withOpacity(0.4), blurRadius: 8)
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 10, color: Colors.white),
                        const SizedBox(width: 3),
                        Text(
                          widget.item['rating'].toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item['name'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.029).clamp(10.0, 13.0),
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 10, color: _gold),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              widget.item['location'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: (width * 0.022).clamp(8.0, 10.0),
                                color: _textDim,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── LUXURY RECOMMENDATION CARD ────────────────────────────────
class _LuxuryRecCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _LuxuryRecCard({required this.item});

  Color get _badgeColor {
    switch (item['badge']) {
      case 'Trending':
        return const Color(0xFFFF6B6B);
      case 'Top Rated':
        return const Color(0xFF6C63FF);
      case 'Favorit':
        return const Color(0xFFFF9F43);
      default:
        return _emeraldDeep;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _bgDeep.withOpacity(0.40),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              item['image'] as String,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: _bgLight,
                child: const Center(
                  child: Icon(Icons.landscape_rounded,
                      color: Colors.white38, size: 60),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Colors.transparent,
                    _bgDeep.withOpacity(0.96),
                  ],
                  stops: const [0.25, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 30,
              bottom: 30,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, _emerald, Colors.transparent],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _badgeColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: _badgeColor.withOpacity(0.4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 10)),
                            const SizedBox(width: 5),
                            Text(
                              item['badge'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: (width * 0.028).clamp(10.0, 12.0),
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _card.withOpacity(0.80),
                          shape: BoxShape.circle,
                          border: Border.all(color: _cardBorder, width: 1),
                        ),
                        child: const Icon(Icons.favorite,
                            color: Color(0xFFFF4757), size: 18),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    item['name'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: (width * 0.053).clamp(18.0, 24.0),
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 13, color: _gold),
                      const SizedBox(width: 4),
                      Text(
                        item['location'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.027).clamp(10.0, 13.0),
                          color: _textDim,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mulai dari',
                            style: GoogleFonts.poppins(
                              fontSize: (width * 0.025).clamp(9.0, 11.0),
                              color: _textDim,
                            ),
                          ),
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                const LinearGradient(colors: [_gold, _goldDeep])
                                    .createShader(bounds),
                            child: Text(
                              'Rp${NumberFormat.decimalPattern('id').format(item['price'])}',
                              style: GoogleFonts.poppins(
                                fontSize: (width * 0.043).clamp(15.0, 20.0),
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          gradient:
                              const LinearGradient(colors: [_gold, _goldDeep]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _gold.withOpacity(0.4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 13, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              item['rating'].toString(),
                              style: GoogleFonts.poppins(
                                fontSize: (width * 0.032).clamp(11.0, 14.0),
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// DISCOVER SCREEN
// ═══════════════════════════════════════════════════════════════
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late final ErrorWidgetBuilder _oldErrorWidgetBuilder;

  final List<Map<String, dynamic>> _all = [
    {
      'id': '1',
      'name': 'Pantai Kuta',
      'location': 'Lombok Tengah',
      'price': 35000,
      'rating': 4.8,
      'distance': '22 km',
      'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'category': 'Pantai'
    },
    {
      'id': '2',
      'name': 'Pantai Senggigi',
      'location': 'Lombok Barat',
      'price': 25000,
      'rating': 4.7,
      'distance': '15 km',
      'image': 'assets/images/Pantai/Pantai Senggigi.jpg',
      'category': 'Pantai'
    },
    {
      'id': '3',
      'name': 'Pantai Mawun',
      'location': 'Lombok Tengah',
      'price': 30000,
      'rating': 4.8,
      'distance': '28 km',
      'image': 'assets/images/Pantai/Pantai Mawun.jpg',
      'category': 'Pantai'
    },
    {
      'id': '4',
      'name': 'Pantai Tanjung Aan',
      'location': 'Lombok Tengah',
      'price': 32000,
      'rating': 4.8,
      'distance': '24 km',
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      'category': 'Pantai'
    },
    {
      'id': '5',
      'name': 'Gunung Rinjani',
      'location': 'Lombok Utara',
      'price': 150000,
      'rating': 4.9,
      'distance': '41 km',
      'image': 'assets/images/Gunung/Gunung Rinjani.jpg',
      'category': 'Gunung'
    },
    {
      'id': '6',
      'name': 'Danau Segara Anak',
      'location': 'Lombok Utara',
      'price': 120000,
      'rating': 4.8,
      'distance': '38 km',
      'image': 'assets/images/Gunung/Danau Segara Anak.jpg',
      'category': 'Gunung'
    },
    {
      'id': '7',
      'name': 'Desa Adat Sade',
      'location': 'Lombok Tengah',
      'price': 25000,
      'rating': 4.7,
      'distance': '19 km',
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'category': 'Budaya'
    },
    {
      'id': '8',
      'name': 'Desa Adat Ende',
      'location': 'Lombok Tengah',
      'price': 25000,
      'rating': 4.6,
      'distance': '21 km',
      'image': 'assets/images/Wisata Budaya/Desa Adat Ende.jpg',
      'category': 'Budaya'
    },
    {
      'id': '9',
      'name': 'Air Terjun Sendang Gile',
      'location': 'Lombok Utara',
      'price': 30000,
      'rating': 4.7,
      'distance': '35 km',
      'image': 'assets/images/Air Terjun/Air Terjun Sendang Gile.jpg',
      'category': 'Air Terjun'
    },
    {
      'id': '10',
      'name': 'Air Terjun Tiu Kelep',
      'location': 'Lombok Utara',
      'price': 30000,
      'rating': 4.8,
      'distance': '36 km',
      'image': 'assets/images/Air Terjun/Air Terjun Tiu Kelep.jpg',
      'category': 'Air Terjun'
    },
    {
      'id': '11',
      'name': 'Gili Trawangan',
      'location': 'Lombok Utara',
      'price': 75000,
      'rating': 4.8,
      'distance': '25 km',
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg',
      'category': 'Gili'
    },
    {
      'id': '12',
      'name': 'Gili Air',
      'location': 'Lombok Utara',
      'price': 65000,
      'rating': 4.9,
      'distance': '28 km',
      'image': 'assets/images/Gili/Gili Air.jpg',
      'category': 'Gili'
    },
    {
      'id': '13',
      'name': 'Gili Meno',
      'location': 'Lombok Utara',
      'price': 60000,
      'rating': 4.7,
      'distance': '26 km',
      'image': 'assets/images/Gili/Gili Meno.jpg',
      'category': 'Gili'
    },
  ];

  String _searchQuery = '';
  String _sortBy = 'Rating';

  List<Map<String, dynamic>> get _filtered {
    var list = _all.where((item) {
      return _searchQuery.isEmpty ||
          item['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          item['location']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
    }).toList();

    if (_sortBy == 'Rating') {
      list.sort(
          (a, b) => (b['rating'] as double).compareTo(a['rating'] as double));
    } else if (_sortBy == 'Harga') {
      list.sort((a, b) => (a['price'] as int).compareTo(b['price'] as int));
    } else if (_sortBy == 'Jarak') {
      list.sort((a, b) {
        final da =
            double.tryParse((a['distance'] as String).replaceAll(' km', '')) ??
                0;
        final db =
            double.tryParse((b['distance'] as String).replaceAll(' km', '')) ??
                0;
        return da.compareTo(db);
      });
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _oldErrorWidgetBuilder = ErrorWidget.builder;
    ErrorWidget.builder = (FlutterErrorDetails details) {
      debugPrint('ErrorWidget captured: ${details.exceptionAsString()}');
      return Container(
        color: _card,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.error_outline, color: Colors.red, size: 40),
            SizedBox(height: 8),
            Text('Terjadi kesalahan. Silakan coba lagi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _textMuted)),
          ],
        ),
      );
    };
  }

  @override
  void dispose() {
    ErrorWidget.builder = _oldErrorWidgetBuilder;
    super.dispose();
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: _bgLight, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text('Urutkan berdasarkan',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary)),
            const SizedBox(height: 14),
            ...['Rating', 'Harga', 'Jarak'].map((sort) {
              final active = _sortBy == sort;
              return GestureDetector(
                onTap: () {
                  setState(() => _sortBy = sort);
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: active
                        ? _emerald.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: active ? _emerald : _cardBorder,
                        width: active ? 1.5 : 1),
                  ),
                  child: Row(
                    children: [
                      Text(sort,
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: active ? _emerald : _textMuted)),
                      const Spacer(),
                      if (active)
                        const Icon(Icons.check_circle_rounded,
                            color: _emerald, size: 20),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final mq = MediaQuery.of(context);
    final width = mq.size.width;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(width * 0.05, 16, width * 0.05, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Discover',
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.068).clamp(22.0, 30.0),
                          fontWeight: FontWeight.w800,
                          color: _textPrimary,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Temukan semua wisata di Lombok ✨',
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.028).clamp(10.0, 13.0),
                          color: _textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _showSortSheet,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: _bgDeep.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.filter_list_rounded,
                        color: _emerald, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.05),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: _bgDeep.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const Icon(Icons.search_rounded, color: _textDim, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: _textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari wisata di Lombok...',
                        hintStyle:
                            GoogleFonts.poppins(fontSize: 13, color: _textDim),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.05),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Semua Destinasi',
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.037).clamp(13.0, 16.0),
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      Text(
                        'Lebih dari ${_all.length} destinasi menunggu untuk kamu jelajahi.',
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.026).clamp(9.0, 12.0),
                          color: _textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _showSortSheet,
                  child: Row(
                    children: [
                      Text(
                        'Urutkan',
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.029).clamp(11.0, 13.0),
                          fontWeight: FontWeight.w600,
                          color: _emerald,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: _emerald, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            size: 48, color: _textDim),
                        const SizedBox(height: 12),
                        Text('Destinasi tidak ditemukan',
                            style: GoogleFonts.poppins(
                                fontSize: 14, color: _textDim)),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      width * 0.04,
                      0,
                      width * 0.04,
                      // padding bawah = nav bar + extra
                      mq.padding.bottom + 90,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: _bgDeep.withOpacity(0.30),
                                blurRadius: 12,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: _FullWidthDestCard(
                              item: item,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        DesaDetailScreen(
                                      desaId: item['id'].toString(),
                                      desaData: {
                                        'nama': item['name'],
                                        'lokasi': item['location'],
                                        'harga_tiket': item['price'],
                                        'rating': item['rating'],
                                        'image_url': item['image'],
                                        'jam_buka': item.containsKey('jam_buka')
                                            ? item['jam_buka']
                                            : '08:00 - 18:00',
                                        'deskripsi': item
                                                .containsKey('deskripsi')
                                            ? item['deskripsi']
                                            : 'Nikmati keindahan alam dan pengalaman tak terlupakan di ${item['name']}.',
                                        'distance': item.containsKey('distance')
                                            ? item['distance']
                                            : '',
                                      },
                                    ),
                                    transitionsBuilder: (_, anim, __, child) =>
                                        FadeTransition(
                                            opacity: anim, child: child),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── FULL-WIDTH DESTINATION CARD ────────────────────────────────
class _FullWidthDestCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  const _FullWidthDestCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cardHeight = (width * 0.55).clamp(190.0, 240.0);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: cardHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              item['image'] as String,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: _card,
                child: const Center(
                    child: Icon(Icons.broken_image, color: Colors.white24)),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    _bgDeep.withOpacity(0.85),
                  ],
                  stops: const [0.35, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _bgDeep.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _cardBorder, width: 1),
                ),
                child: Text(
                  item['category'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: (width * 0.027).clamp(10.0, 12.0),
                    fontWeight: FontWeight.w600,
                    color: _emerald,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 20,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _emerald,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _emerald.withOpacity(0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(Icons.arrow_forward_ios_rounded,
                    size: 16, color: _bgDeep),
              ),
            ),
            Positioned(
              left: 16,
              right: 72,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['name'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: (width * 0.052).clamp(18.0, 24.0),
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 13, color: _textMuted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          item['location'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: (width * 0.028).clamp(10.0, 13.0),
                            color: _textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 15, color: _gold),
                      const SizedBox(width: 3),
                      Text(
                        item['rating'].toString(),
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.031).clamp(11.0, 14.0),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                            color: _textDim, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item['distance'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: (width * 0.028).clamp(10.0, 13.0),
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── STAT ITEM ─────────────────────────────────────────────────
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatItem(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: _emerald),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _textPrimary)),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: _textDim)),
      ],
    );
  }
}

// ─── VERTICAL DIVIDER ──────────────────────────────────────────
class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: _cardBorder);
  }
}
