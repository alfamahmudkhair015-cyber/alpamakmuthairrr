import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:desa_wisata/services/auth_service.dart';
import 'package:desa_wisata/services/desa_data_provider.dart';
import 'package:desa_wisata/services/notification_service.dart';
import 'package:desa_wisata/utils/platform_file.dart';
import 'booking_screen.dart';
import 'desa_detail_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

// ─── COLOR TOKENS (Material 3 light theme, sesuai HTML) ────────
const _primary = Color(0xFF006877);
const _onPrimary = Color(0xFFFFFFFF);
const _primaryContainer = Color(0xFF00A9C1);
const _secondaryContainer = Color(0xFFCBE2FA);
const _onSecondaryContainer = Color(0xFF4F6579);
const _surface = Color(0xFFF7F9FB);
const _surfaceContainerLowest = Color(0xFFFFFFFF);
const _surfaceContainer = Color(0xFFECEEF0);
const _surfaceContainerHigh = Color(0xFFE6E8EA);
const _onSurface = Color(0xFF191C1E);
const _onSurfaceVariant = Color(0xFF3D494C);
const _outline = Color(0xFF6D797C);
const _outlineVariant = Color(0xFFBCC9CC);
const _gold = Color(0xFFEAB308);

int _normalizeDiscoverPrice(dynamic raw) {
  if (raw is int) return raw;
  if (raw is String) {
    return int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }
  return 0;
}

int _clampDiscoverPrice(dynamic raw) {
  final price = _normalizeDiscoverPrice(raw);
  return price < 75000 ? 75000 : price;
}

String _formatDiscoverPrice(dynamic raw) {
  return NumberFormat.currency(
    locale: 'id',
    symbol: 'IDR ',
    decimalDigits: 0,
  ).format(_clampDiscoverPrice(raw));
}

Widget _destinationImage(
  String image, {
  BoxFit fit = BoxFit.cover,
  Widget? fallback,
}) {
  final fallbackWidget = fallback ??
      Container(
        color: _surfaceContainerHigh,
        child: const Icon(
          Icons.landscape_rounded,
          color: _outlineVariant,
          size: 40,
        ),
      );

  if (image.isEmpty) return fallbackWidget;
  if (image.startsWith('http')) {
    return Image.network(
      image,
      fit: fit,
      errorBuilder: (_, __, ___) => fallbackWidget,
    );
  }
  return Image.asset(
    image,
    fit: fit,
    errorBuilder: (_, __, ___) => fallbackWidget,
  );
}

// ═══════════════════════════════════════════════════════════════
// USER HOME SCREEN — shell dengan bottom nav
// ═══════════════════════════════════════════════════════════════
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});
  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeContent(),
      const DiscoverScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: _surface,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) =>
            FadeTransition(opacity: anim, child: child),
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: screens[_selectedIndex],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

// ─── BOTTOM NAV ────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceContainerLowest.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4)),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  index: 0,
                  selected: selectedIndex,
                  onTap: onTap),
              _NavItem(
                  icon: Icons.explore_rounded,
                  label: 'Explore',
                  index: 1,
                  selected: selectedIndex,
                  onTap: onTap),
              _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  index: 2,
                  selected: selectedIndex,
                  onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index, selected;
  final ValueChanged<int> onTap;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.index,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = index == selected;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: isActive
            ? const EdgeInsets.symmetric(horizontal: 20, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? _secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? _filledIcon(icon) : icon,
              size: 22,
              color: isActive ? _onSecondaryContainer : _outline,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isActive ? _onSecondaryContainer : _outline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _filledIcon(IconData icon) {
    if (icon == Icons.home_outlined) return Icons.home;
    if (icon == Icons.explore_rounded) return Icons.explore;
    if (icon == Icons.person_outline_rounded) return Icons.person;
    return icon;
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

class _HomeContentState extends State<HomeContent> {
  String _selectedCategory = 'Semua';
  int _heroBannerPage = 0;
  final PageController _heroController = PageController(viewportFraction: 0.85);
  Timer? _autoScrollTimer;
  String _searchQuery = '';

  int _normalizePrice(dynamic raw) {
    if (raw is int) return raw;
    if (raw is String) {
      return int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    }
    return 0;
  }

  int _clampPrice(dynamic raw) {
    final price = _normalizePrice(raw);
    return price < 75000 ? 75000 : price;
  }

  String _formatPrice(dynamic raw) {
    final price = _clampPrice(raw);
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'IDR ',
      decimalDigits: 0,
    ).format(price);
  }

  final _categories = [
    {'label': 'Semua', 'icon': Icons.grid_view_rounded},
    {'label': 'Pantai', 'icon': Icons.beach_access_rounded},
    {'label': 'Gunung', 'icon': Icons.landscape_rounded},
    {'label': 'Budaya', 'icon': Icons.account_balance_rounded},
    {'label': 'Gili', 'icon': Icons.water_rounded},
  ];

  final _heroItems = [
    {
      'name': 'Gili Trawangan',
      'location': 'Gili Indah',
      'rating': 4.8,
      'price': 170000,
      'badge': 'Most Popular',
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg',
    },
    {
      'name': 'Pantai Kuta Mandalika',
      'location': 'Lombok Tengah',
      'rating': 4.8,
      'price': 160000,
      'badge': 'Most Popular',
      'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
    },
    {
      'name': 'Pantai Tanjung Aan',
      'location': 'Lombok Tengah',
      'rating': 4.8,
      'price': 145000,
      'badge': 'Most Popular',
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
    },
    {
      'name': 'Air Terjun Sendang Gile',
      'location': 'Senaru',
      'rating': 4.7,
      'price': 150000,
      'badge': 'Rekomendasi',
      'image': 'assets/images/Air Terjun/Air Terjun Sendang Gile.jpg',
    },
    {
      'name': 'Desa Adat Sade',
      'location': 'Rembitan',
      'rating': 4.6,
      'price': 100000,
      'badge': 'Kebudayaan',
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
    },
  ];

  final _popularItems = [
    {
      'id': '10',
      'name': 'Gili Trawangan',
      'location': 'Gili Indah',
      'price': 170000,
      'rating': 4.8,
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg',
      'category': 'Gili'
    },
    {
      'id': '1',
      'name': 'Pantai Kuta Mandalika',
      'location': 'Lombok Tengah',
      'price': 160000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'category': 'Pantai'
    },
    {
      'id': '11',
      'name': 'Pantai Tanjung Aan',
      'location': 'Lombok Tengah',
      'price': 145000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      'category': 'Pantai'
    },
    {
      'id': '12',
      'name': 'Bukit Merese',
      'location': 'Lombok Barat',
      'price': 120000,
      'rating': 4.7,
      'image': 'assets/images/Bukit & Spot/Bukit Merese.jpg',
      'category': 'Budaya'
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
      'id': '13',
      'name': 'Pantai Pink',
      'location': 'Lombok Timur',
      'price': 125000,
      'rating': 4.6,
      'image': 'assets/images/Pantai/Pantai Semeti.jpg',
      'category': 'Pantai'
    },
    {
      'id': '14',
      'name': 'Air Terjun Tiu Kelep',
      'location': 'Senaru',
      'price': 135000,
      'rating': 4.7,
      'image': 'assets/images/Air Terjun/Air Terjun Tiu Kelep.jpg',
      'category': 'Budaya'
    },
    {
      'id': '8',
      'name': 'Desa Adat Sade',
      'location': 'Rembitan',
      'price': 100000,
      'rating': 4.7,
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'category': 'Budaya'
    },
    {
      'id': '9',
      'name': 'Sembalun',
      'location': 'Lombok Timur',
      'price': 120000,
      'rating': 4.8,
      'image': 'assets/images/Gunung/Sembalun.jpg',
      'category': 'Gunung'
    },
    {
      'id': '2',
      'name': 'Pantai Selong Belanak',
      'location': 'Lombok Tengah',
      'price': 125000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Selong Belanak.jpg',
      'category': 'Pantai'
    },
    // Tambahan destinasi populer sesuai permintaan
    {
      'id': '15',
      'name': 'Gili Air',
      'location': 'Gili Indah',
      'price': 155000,
      'rating': 4.7,
      'image': 'assets/images/Gili/Gili Air.jpg',
      'category': 'Gili'
    },
    {
      'id': '16',
      'name': 'Gili Meno',
      'location': 'Gili Indah',
      'price': 150000,
      'rating': 4.6,
      'image': 'assets/images/Gili/Gili Meno.jpg',
      'category': 'Gili'
    },
    {
      'id': '17',
      'name': 'Pantai Tangsi (Pink Beach)',
      'location': 'Lombok Timur',
      'price': 140000,
      'rating': 4.7,
      'image': 'assets/images/Pantai/Pantai Pink.jpg',
      'category': 'Pantai'
    },
    {
      'id': '18',
      'name': 'Sirkuit Mandalika',
      'location': 'Mandalika',
      'price': 200000,
      'rating': 4.5,
      'image': 'assets/images/Logo/mandalika.jpg',
      'category': 'Atraksi'
    },
  ];

  final _recommendations = [
    {
      'name': 'Air Terjun Sendang Gile',
      'location': 'Senaru',
      'price': 150000,
      'rating': 4.7,
      'reviews': '1.2k Reviews',
      'image': 'assets/images/Air Terjun/Air Terjun Sendang Gile.jpg'
    },
    {
      'name': 'Desa Adat Sade',
      'location': 'Rembitan',
      'price': 100000,
      'rating': 4.6,
      'reviews': '3.5k Reviews',
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg'
    },
    {
      'name': 'Pantai Mawun',
      'location': 'Lombok Tengah',
      'price': 140000,
      'rating': 4.8,
      'reviews': '2.1k Reviews',
      'image': 'assets/images/Pantai/Pantai Mawun.jpg'
    },
  ];

  List<Map<String, dynamic>> get _filteredPopular => _selectedCategory ==
          'Semua'
      ? _popularItems
      : _popularItems.where((d) => d['category'] == _selectedCategory).toList();

  @override
  void initState() {
    super.initState();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      if (!_heroController.hasClients) return;
      final next = (_heroBannerPage + 1) % _heroItems.length;
      _heroController.animateToPage(next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ── FIX: jangan biarkan exception dari Provider membuat seluruh
    // HomeContent gagal render (layar abu-abu kosong). Bungkus dengan
    // try-catch dan fallback ke data lokal jika provider error/null.
    AuthService? authService;
    DesaDataProvider? desaProvider;
    try {
      authService = Provider.of<AuthService>(context);
    } catch (_) {
      authService = null;
    }
    try {
      desaProvider = Provider.of<DesaDataProvider>(context);
    } catch (_) {
      desaProvider = null;
    }

    final userName = authService?.currentUser?.name ?? 'Traveler';

    // Gabungkan data dari provider (jika ada) dengan default lokal, hilangkan duplikat
    final List<Map<String, dynamic>> _providerHero =
        desaProvider?.heroItems ?? [];
    final List<Map<String, dynamic>> combined = [
      ..._providerHero,
      ..._heroItems
    ];
    final List<Map<String, dynamic>> heroItems = [];
    final seenNames = <String>{};
    for (final item in combined) {
      final name = (item['name'] ?? '').toString();
      if (name.isEmpty) continue;
      if (seenNames.add(name)) heroItems.add(item);
      if (heroItems.length >= 5) break; // tampilkan maksimal 5
    }

    // Gabungkan data provider (jika ada) dengan daftar lokal `_popularItems`.
    // Ini memastikan item lokal yang baru ditambahkan muncul meskipun provider
    // mengembalikan daftar `desas`.
    final List<Map<String, dynamic>> providerDesas = desaProvider?.desas ?? [];
    final List<Map<String, dynamic>> combinedPopular = [];
    final seenIds = <String>{};
    for (final d in [...providerDesas, ..._popularItems]) {
      final id = (d['id'] ?? d['name'] ?? '').toString();
      if (id.isEmpty) continue;
      if (seenIds.add(id)) combinedPopular.add(d);
    }

    // Terapkan pencarian teks terhadap nama atau lokasi
    final String q = _searchQuery.trim().toLowerCase();
    final List<Map<String, dynamic>> searchFiltered = q.isEmpty
        ? combinedPopular
        : combinedPopular.where((d) {
            final name = (d['name'] ?? '').toString().toLowerCase();
            final loc = (d['location'] ?? '').toString().toLowerCase();
            return name.contains(q) || loc.contains(q);
          }).toList();

    final List<Map<String, dynamic>> filteredPopular =
        _selectedCategory == 'Semua'
            ? searchFiltered
            : searchFiltered
                .where((d) => d['category'] == _selectedCategory)
                .toList();

    final List<Map<String, dynamic>> recommendations =
        searchFiltered.take(5).toList();

    final List<Map<String, dynamic>> promos = desaProvider?.promos ?? [];

    return Container(
      color: _surfaceContainerLowest,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAppBar(authService, userName),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 16),
              _buildCategories(),
              const SizedBox(height: 20),
              if (heroItems.isNotEmpty) ...[
                _buildHeroCarousel(heroItems),
                const SizedBox(height: 8),
                _buildDotIndicators(heroItems.length),
                const SizedBox(height: 28),
              ],
              _buildSectionHeader('Wisata Terpopuler', 'Lihat semua'),
              const SizedBox(height: 14),
              _buildPopularCards(filteredPopular),
              const SizedBox(height: 28),
              _buildSectionHeader('Rekomendasi untukmu', 'Lihat semua'),
              const SizedBox(height: 14),
              _buildRecommendations(recommendations),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  // ── APP BAR ────────────────────────────────────────────────
  Widget _buildAppBar(AuthService? authService, String userName) {
    final photoUrl = authService?.currentUser?.photoUrl;

    Widget avatarChild;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      if (photoUrl.startsWith('http')) {
        avatarChild = Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.person, color: _onSurfaceVariant, size: 26),
        );
      } else if (kIsWeb) {
        avatarChild =
            const Icon(Icons.person, color: _onSurfaceVariant, size: 26);
      } else {
        avatarChild = Image.file(
          fileFromPath(photoUrl),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.person, color: _onSurfaceVariant, size: 26),
        );
      }
    } else {
      avatarChild = Image.asset(
        'assets/images/avatar.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.person, color: _onSurfaceVariant, size: 26),
      );
    }

    return Container(
      color: _surfaceContainerLowest,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          // Gradient ring avatar
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFEAB308),
                  Color(0xFF22C55E),
                  Color(0xFF059669)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: _surfaceContainerLowest),
              child: ClipOval(child: avatarChild),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang,',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, color: _onSurfaceVariant),
                ),
                RichText(
                  text: TextSpan(children: [
                    TextSpan(
                      text: 'Gabung ',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _onSurface),
                    ),
                    TextSpan(
                      text: 'ARUNIKA',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _primary),
                    ),
                  ]),
                ),
                Row(
                  children: [
                    Text(
                      'Jelajahi keindahan Lombok',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 10, color: _outline),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.north_east_rounded,
                        size: 12, color: _outline),
                  ],
                ),
              ],
            ),
          ),
          // Bell button
          Consumer<NotificationService>(
            builder: (context, notifService, child) {
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: _surfaceContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.notifications_none_rounded,
                          color: _onSurfaceVariant, size: 20),
                    ),
                    if (notifService.unreadCount > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _gold,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: _gold.withOpacity(0.6), blurRadius: 6)
                            ],
                          ),
                          child: Center(
                            child: Text(
                              notifService.unreadCount > 9
                                  ? '9+'
                                  : notifService.unreadCount.toString(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 8,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── SEARCH BAR ─────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: _surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _outlineVariant.withOpacity(0.4)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3))
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const Icon(Icons.search_rounded, color: _outline, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 14, color: _onSurface),
                      decoration: InputDecoration(
                        hintText: 'Cari destinasi wisata...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 14, color: _outlineVariant),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // filter button removed per request
        ],
      ),
    );
  }

  // ── CATEGORIES ─────────────────────────────────────────────
  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat['label'];
          return GestureDetector(
            onTap: () =>
                setState(() => _selectedCategory = cat['label'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? _primary : _surfaceContainerLowest,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isSelected ? _primary : _outlineVariant,
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                            color: _primary.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat['icon'] as IconData,
                    size: 16,
                    color: isSelected ? _onPrimary : _onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat['label'] as String,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? _onPrimary : _onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── HERO CAROUSEL ──────────────────────────────────────────
  Widget _buildHeroCarousel(List<Map<String, dynamic>> heroItems) {
    return SizedBox(
      height: 170,
      child: PageView.builder(
        controller: _heroController,
        itemCount: heroItems.length,
        onPageChanged: (i) => setState(() => _heroBannerPage = i),
        itemBuilder: (context, index) {
          final item = heroItems[index];
          final name = item['name']?.toString() ?? '';
          final location = item['location']?.toString() ?? '';
          final badge = item['badge']?.toString() ?? '';
          final image = item['image']?.toString() ?? '';
          final ratingStr = item['rating']?.toString() ?? '-';

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  _fadeRoute(DesaDetailScreen(
                    desaId: '${index + 1}',
                    desaData: {
                      'nama': name,
                      'lokasi': location,
                      'harga_tiket': _clampPrice(item['price']),
                      'rating': item['rating'],
                      'image_url': image,
                      'deskripsi': 'Nikmati pemandangan indah di $name.',
                      'jam_buka': '08:00 - 18:00',
                    },
                  ))),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _destinationImage(
                      image,
                      fallback: Container(color: _surfaceContainerHigh),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.65)
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(badge,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        size: 13, color: Color(0xFFEAB308)),
                                    const SizedBox(width: 3),
                                    Text(ratingStr,
                                        style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: _onSurface)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(name,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.2)),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  size: 13, color: Colors.white70),
                              const SizedBox(width: 3),
                              Text(location,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12, color: Colors.white70)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDotIndicators(int itemCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (i) {
        final isActive = i == _heroBannerPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 24 : 8,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? _primary : _outlineVariant,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  // ── SECTION HEADER ─────────────────────────────────────────
  Widget _buildSectionHeader(String title, String action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _onSurface)),
          Row(
            children: [
              Text(action,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _primary)),
              const Icon(Icons.chevron_right_rounded,
                  color: _primary, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  // ── POPULAR CARDS ──────────────────────────────────────────
  Widget _buildPopularCards(List<Map<String, dynamic>> popularItems) {
    if (popularItems.isEmpty) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Text('Belum ada destinasi',
              style:
                  GoogleFonts.plusJakartaSans(fontSize: 13, color: _outline)),
        ),
      );
    }
    return SizedBox(
      height: 226,
      child: ListView.builder(
        padding: const EdgeInsets.only(left: 20, right: 8),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: popularItems.length,
        itemBuilder: (context, index) {
          final item = popularItems[index];
          final name = item['name']?.toString() ?? '';
          final location = item['location']?.toString() ?? '';
          final image = item['image']?.toString() ?? '';
          final ratingStr = item['rating']?.toString() ?? '-';

          return GestureDetector(
            onTap: () => Navigator.push(
                context,
                _fadeRoute(DesaDetailScreen(
                  desaId: item['id']?.toString() ?? '',
                  desaData: {
                    'nama': name,
                    'lokasi': location,
                    'harga_tiket': _clampPrice(item['price']),
                    'rating': item['rating'],
                    'image_url': image,
                    'deskripsi': 'Nikmati pemandangan indah di $name.',
                    'jam_buka': '08:00 - 18:00',
                  },
                ))),
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 10, bottom: 4, top: 2),
              decoration: BoxDecoration(
                color: _surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 138,
                          width: double.infinity,
                          child: _destinationImage(image),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 12, color: Color(0xFFEAB308)),
                                const SizedBox(width: 3),
                                Text(ratingStr,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _onSurface)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _onSurface)),
                        const SizedBox(height: 5),
                        Text(_formatPrice(item['price']),
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _primary)),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                size: 12, color: _outline),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11, color: _outline)),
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
        },
      ),
    );
  }

  // ── RECOMMENDATIONS LIST ───────────────────────────────────
  Widget _buildRecommendations(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text('Belum ada rekomendasi',
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: _outline)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: items.map((item) {
          final name = item['name']?.toString() ?? '';
          final location = item['location']?.toString() ?? '';
          final image = item['image']?.toString() ?? '';
          final ratingStr = item['rating']?.toString() ?? '-';
          final price = item['price']?.toString() ?? '';
          final reviews = item['reviews']?.toString() ?? '';

          return GestureDetector(
            onTap: () {
              // determine numeric price and enforce minimum 50k
              final priceVal = _clampPrice(item['price']);
              Navigator.push(
                context,
                _fadeRoute(DesaDetailScreen(
                  desaId: name.replaceAll(' ', '_'),
                  desaData: {
                    'nama': name,
                    'lokasi': location,
                    'harga_tiket': priceVal,
                    'rating': item['rating'],
                    'image_url': image,
                    'deskripsi': 'Nikmati pemandangan indah di $name.',
                    'jam_buka': '08:00 - 18:00',
                  },
                )),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 70,
                      height: 70,
                      child: _destinationImage(
                        image,
                        fallback: Container(
                          color: _surfaceContainerHigh,
                          child: const Icon(
                            Icons.landscape_rounded,
                            color: _outlineVariant,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(name,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _onSurface)),
                            ),
                            const SizedBox(width: 6),
                            // Format price: support numeric and 'Free' strings
                            Builder(builder: (context) {
                              final raw = item['price'];
                              String display;
                              Color color = _primary;
                              if (raw == null) {
                                display = '';
                              } else if (raw is String &&
                                  raw.toLowerCase() == 'free') {
                                display = 'Free';
                                color = const Color(0xFF16A34A);
                              } else {
                                display = _formatPrice(raw);
                              }
                              return Text(display,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ));
                            }),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                size: 11, color: _outline),
                            const SizedBox(width: 2),
                            Text(location,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11, color: _outline)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _secondaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star_rounded,
                                      size: 12, color: Color(0xFFEAB308)),
                                  const SizedBox(width: 3),
                                  Text(ratingStr,
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _onSecondaryContainer)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(reviews,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10, color: _onSurfaceVariant)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  PageRoute _fadeRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      );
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
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  String _sortBy = 'Rating';

  final List<Map<String, dynamic>> _all = [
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
      'id': '12',
      'name': 'Gili Air',
      'location': 'Lombok Utara',
      'price': 155000,
      'rating': 4.9,
      'distance': '28 km',
      'image': 'assets/images/Gili/Gili Air.jpg',
      'category': 'Gili'
    },
    {
      'id': '1',
      'name': 'Pantai Kuta Mandalika',
      'location': 'Lombok Tengah',
      'price': 160000,
      'rating': 4.8,
      'distance': '22 km',
      'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'category': 'Pantai'
    },
    {
      'id': '11',
      'name': 'Gili Trawangan',
      'location': 'Lombok Utara',
      'price': 170000,
      'rating': 4.8,
      'distance': '25 km',
      'image': 'assets/images/Gili/Gili Trawangan 3.jpg',
      'category': 'Gili'
    },
    {
      'id': '3',
      'name': 'Pantai Mawun',
      'location': 'Lombok Tengah',
      'price': 140000,
      'rating': 4.8,
      'distance': '28 km',
      'image': 'assets/images/Pantai/Pantai Mawun.jpg',
      'category': 'Pantai'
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
      'id': '10',
      'name': 'Air Terjun Tiu Kelep',
      'location': 'Lombok Utara',
      'price': 135000,
      'rating': 4.8,
      'distance': '36 km',
      'image': 'assets/images/Air Terjun/Air Terjun Tiu Kelep.jpg',
      'category': 'Air Terjun'
    },
    {
      'id': '2',
      'name': 'Pantai Senggigi',
      'location': 'Lombok Barat',
      'price': 75000,
      'rating': 4.7,
      'distance': '15 km',
      'image': 'assets/images/Pantai/Pantai Senggigi.jpg',
      'category': 'Pantai'
    },
    {
      'id': '7',
      'name': 'Desa Adat Sade',
      'location': 'Lombok Tengah',
      'price': 100000,
      'rating': 4.7,
      'distance': '19 km',
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'category': 'Budaya'
    },
    {
      'id': '9',
      'name': 'Air Terjun Sendang Gile',
      'location': 'Lombok Utara',
      'price': 150000,
      'rating': 4.7,
      'distance': '35 km',
      'image': 'assets/images/Air Terjun/Air Terjun Sendang Gile.jpg',
      'category': 'Air Terjun'
    },
    {
      'id': '13',
      'name': 'Gili Meno',
      'location': 'Lombok Utara',
      'price': 150000,
      'rating': 4.7,
      'distance': '26 km',
      'image': 'assets/images/Gili/Gili Meno.jpg',
      'category': 'Gili'
    },
    {
      'id': '4',
      'name': 'Pantai Tanjung Aan',
      'location': 'Lombok Tengah',
      'price': 145000,
      'rating': 4.8,
      'distance': '24 km',
      'image': 'assets/images/Pantai/Pantai Tanjung Aan.jpg',
      'category': 'Pantai'
    },
    {
      'id': '8',
      'name': 'Desa Adat Ende',
      'location': 'Lombok Tengah',
      'price': 75000,
      'rating': 4.6,
      'distance': '21 km',
      'image': 'assets/images/Wisata Budaya/Desa Adat Ende.jpg',
      'category': 'Budaya'
    },
  ];

  final _categories = [
    'Semua',
    'Gunung',
    'Pantai',
    'Gili',
    'Air Terjun',
    'Budaya'
  ];

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> source) {
    final baseList = source.isEmpty ? _all : source;
    var list = baseList.where((item) {
      final matchSearch = _searchQuery.isEmpty ||
          item['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          item['location']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      final matchCat =
          _selectedCategory == 'Semua' || item['category'] == _selectedCategory;
      return matchSearch && matchCat;
    }).toList();

    if (_sortBy == 'Rating') {
      list.sort((a, b) {
        final ar = a['rating'] is num
            ? (a['rating'] as num).toDouble()
            : double.tryParse(a['rating']?.toString() ?? '') ?? 0;
        final br = b['rating'] is num
            ? (b['rating'] as num).toDouble()
            : double.tryParse(b['rating']?.toString() ?? '') ?? 0;
        return br.compareTo(ar);
      });
    } else if (_sortBy == 'Harga') {
      list.sort((a, b) =>
          _normalizeDiscoverPrice(a['price']).compareTo(
            _normalizeDiscoverPrice(b['price']),
          ));
    } else {
      list.sort((a, b) {
        final da = double.tryParse(
              (a['distance'] ?? '').toString().replaceAll(' km', ''),
            ) ??
            0;
        final db = double.tryParse(
              (b['distance'] ?? '').toString().replaceAll(' km', ''),
            ) ??
            0;
        return da.compareTo(db);
      });
    }
    return list;
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surfaceContainerLowest,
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
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      color: _outlineVariant,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text('Urutkan berdasarkan',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _onSurface)),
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
                        ? _primary.withOpacity(0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: active ? _primary : _outlineVariant,
                        width: active ? 1.5 : 1),
                  ),
                  child: Row(
                    children: [
                      Text(sort,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: active ? _primary : _onSurfaceVariant)),
                      const Spacer(),
                      if (active)
                        const Icon(Icons.check_circle_rounded,
                            color: _primary, size: 20),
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
    final desaProvider = Provider.of<DesaDataProvider>(context);
    final filtered = _filtered(desaProvider.desas);

    return Container(
      color: _surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HEADER ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Explore',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: _onSurface,
                                height: 1.1)),
                        const SizedBox(height: 2),
                        Text('Temukan semua wisata di Lombok ✨',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 12, color: _onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // ── SEARCH ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: _surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: _outlineVariant.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(Icons.search_rounded,
                              color: _outline, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              onChanged: (v) =>
                                  setState(() => _searchQuery = v),
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12, color: _onSurface),
                              decoration: InputDecoration(
                                hintText: 'Cari wisata di Lombok...',
                                hintStyle: GoogleFonts.plusJakartaSans(
                                    fontSize: 12, color: _outlineVariant),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 0),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // ── SECTION TITLE + SORT ─────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Semua Destinasi',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _onSurface)),
                  GestureDetector(
                    onTap: _showSortSheet,
                    child: Row(
                      children: [
                        Text('Urutkan',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _primary)),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            color: _primary, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // ── CATEGORY CHIPS ───────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _categories.map((cat) {
                  final isActive = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 9),
                      decoration: BoxDecoration(
                        color: isActive ? _primary : _surfaceContainer,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                    color: _primary.withOpacity(0.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ]
                            : [],
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isActive ? _onPrimary : _onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            // ── DESTINATION LIST ─────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded,
                              size: 48, color: _outlineVariant),
                          const SizedBox(height: 12),
                          Text('Destinasi tidak ditemukan',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14, color: _outline)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => _DiscoverCard(
                        item: filtered[i],
                        onTap: () => Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => DesaDetailScreen(
                              desaId: filtered[i]['id']?.toString() ?? '',
                              desaData: {
                                'nama': filtered[i]['name'],
                                'lokasi': filtered[i]['location'],
                                'harga_tiket':
                                    _clampDiscoverPrice(filtered[i]['price']),
                                'rating': filtered[i]['rating'],
                                'image_url': filtered[i]['image'],
                                'deskripsi':
                                    'Nikmati pemandangan indah di ${filtered[i]['name']}.',
                                'jam_buka': '08:00 - 18:00',
                              },
                            ),
                            transitionsBuilder: (_, anim, __, child) =>
                                FadeTransition(opacity: anim, child: child),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── DISCOVER CARD — Full height with glassmorphism ────────────
class _DiscoverCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  const _DiscoverCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 7))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              _destinationImage(
                item['image']?.toString() ?? '',
                fallback: Container(
                  color: _surfaceContainerHigh,
                  child: const Icon(
                    Icons.landscape_rounded,
                    color: _outlineVariant,
                    size: 80,
                  ),
                ),
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.78)
                    ],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
              // Category badge top-left
              Positioned(
                top: 20,
                left: 20,
                    child: _GlassChip(
                      label: item['category']?.toString() ?? 'Wisata',
                    ),
              ),
              // Info panel bottom — glassmorphism card
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.2), width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item['name']?.toString() ?? 'Wisata Lombok',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.2),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded,
                                    size: 10, color: Colors.white70),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                      item['location']?.toString() ??
                                          'Lombok, Indonesia',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10, color: Colors.white70)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          size: 12, color: Color(0xFFEAB308)),
                                      const SizedBox(width: 2),
                                      Text(item['rating'].toString(),
                                          style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                      color: Colors.white54,
                                      shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 8),
                                Text((item['distance'] ?? '-').toString(),
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11, color: Colors.white70)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _formatDiscoverPrice(item['price']),
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _primaryContainer,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: _primaryContainer.withOpacity(0.4),
                                blurRadius: 10)
                          ],
                        ),
                        child: const Icon(Icons.arrow_forward_rounded,
                            color: _onPrimary, size: 18),
                      ),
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
}

// ─── GLASS CHIP ────────────────────────────────────────────────
class _GlassChip extends StatelessWidget {
  final String label;
  const _GlassChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1),
      ),
      child: Text(label,
          style: GoogleFonts.plusJakartaSans(
              fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
    );
  }
}
