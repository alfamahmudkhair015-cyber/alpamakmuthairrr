import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../themes/admin_theme.dart';
import '../../../widgets/admin/admin_shared_widgets.dart';

class _TiketData {
  final String title;
  final String category;
  final String price;
  final IconData icon;

  _TiketData({
    required this.title,
    required this.category,
    required this.price,
    required this.icon,
  });
}

class ManageTiketScreen extends StatefulWidget {
  const ManageTiketScreen({super.key});

  @override
  State<ManageTiketScreen> createState() => _ManageTiketScreenState();
}

class _ManageTiketScreenState extends State<ManageTiketScreen> {
  int _selectedCategory = 0;
  late String _searchQuery;
  final _categories = ['Semua', 'Alam', 'Budaya', 'Edukasi'];

  final _allTikets = [
    _TiketData(
      title: 'Tiket Danau Biru',
      category: 'Alam',
      price: 'Rp 45.000',
      icon: Icons.water,
    ),
    _TiketData(
      title: 'Tur Adat',
      category: 'Budaya',
      price: 'Rp 75.000',
      icon: Icons.temple_buddhist,
    ),
    _TiketData(
      title: 'Workshop Anyaman',
      category: 'Edukasi',
      price: 'Rp 120.000',
      icon: Icons.school,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchQuery = '';
  }

  @override
  Widget build(BuildContext context) {
    final filteredTikets = _getFilteredTikets();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              AdminSearchBar(
                hint: 'Cari tiket...',
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
              const SizedBox(height: 16),

              // Category filter
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final isActive = i == _selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AdminAppTheme.primary
                              : AdminAppTheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _categories[i],
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? AdminAppTheme.onPrimary
                                : AdminAppTheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Tiket list
              if (filteredTikets.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Tiket tidak ditemukan',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AdminAppTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ..._buildTiketList(filteredTikets),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }

  List<_TiketData> _getFilteredTikets() {
    var filtered = _allTikets;

    // Filter by category
    final selectedCategoryName = _categories[_selectedCategory];
    if (selectedCategoryName != 'Semua') {
      filtered =
          filtered.where((t) => t.category == selectedCategoryName).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.category.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return filtered;
  }

  List<Widget> _buildTiketList(List<_TiketData> tikets) {
    return tikets
        .map((tiket) => AdminCard(
              onTap: () {
                // TODO: Implementasi edit atau detail tiket
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Edit: ${tiket.title}')),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AdminAppTheme.secondary.withOpacity(0.2),
                          AdminAppTheme.primaryContainer.withOpacity(0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(tiket.icon,
                        color: AdminAppTheme.secondary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tiket.title,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AdminAppTheme.onSurface,
                          ),
                        ),
                        Text(
                          tiket.category,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AdminAppTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    tiket.price,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AdminAppTheme.primary,
                    ),
                  ),
                ],
              ),
            ))
        .toList()
        .fold<List<Widget>>([], (list, item) {
      list.add(item);
      list.add(const SizedBox(height: 12));
      return list;
    });
  }
}
