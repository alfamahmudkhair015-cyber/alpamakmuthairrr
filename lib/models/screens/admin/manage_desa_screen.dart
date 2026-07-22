import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../themes/admin_theme.dart';
import '../../../widgets/admin/admin_shared_widgets.dart';
import '../../../services/desa_data_provider.dart';

class ManageDesaScreen extends StatefulWidget {
  const ManageDesaScreen({super.key});

  @override
  State<ManageDesaScreen> createState() => _ManageDesaScreenState();
}

class _ManageDesaScreenState extends State<ManageDesaScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _wisataNameController = TextEditingController();
  final TextEditingController _wisataLocationController =
      TextEditingController();
  final TextEditingController _wisataCategoryController =
      TextEditingController();
  final TextEditingController _wisataPriceController = TextEditingController();
  final TextEditingController _wisataImageController = TextEditingController();
  final TextEditingController _wisataDescriptionController =
      TextEditingController();
  final TextEditingController _promoTitleController = TextEditingController();
  final TextEditingController _promoDetailsController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _wisataNameController.dispose();
    _wisataLocationController.dispose();
    _wisataCategoryController.dispose();
    _wisataPriceController.dispose();
    _wisataImageController.dispose();
    _wisataDescriptionController.dispose();
    _promoTitleController.dispose();
    _promoDetailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desaData = Provider.of<DesaDataProvider>(context);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const AdminSearchBar(hint: 'Cari desa...'),
              const SizedBox(height: 20),
              _buildActionRow(),
              const SizedBox(height: 24),
              _buildSectionHeader(
                  'Daftar Desa Wisata', 'Tambah Wisata', _showAddWisataSheet),
              const SizedBox(height: 16),
              ..._buildDesaList(desaData.desas),
              const SizedBox(height: 24),
              _buildPromoSection(desaData.promos),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          child: AdminCard(
            onTap: _showAddWisataSheet,
            backgroundColor: AdminAppTheme.surfaceContainerHigh,
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AdminAppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.add_business_rounded,
                      color: AdminAppTheme.onPrimary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tambah Wisata',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AdminAppTheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tambahkan desa atau wisata baru di sini.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AdminAppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AdminCard(
            onTap: _showManagePromoSheet,
            backgroundColor: AdminAppTheme.surfaceContainerHigh,
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AdminAppTheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.local_offer_rounded,
                      color: AdminAppTheme.onSecondary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Event & Diskon',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AdminAppTheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kelola penawaran dan promosi di sini.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AdminAppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
      String title, String actionLabel, VoidCallback onAction) {
    return SectionHeader(
      title: title,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  List<Widget> _buildDesaList(List<Map<String, dynamic>> desas) {
    return desas
        .map((desa) => AdminCard(
              onTap: () {},
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: _buildWisataImage(desa['image']?.toString() ?? ''),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          desa['name']!,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AdminAppTheme.onSurface,
                          ),
                        ),
                        Text(
                          desa['location']!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AdminAppTheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${desa['visitors']} pengunjung',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AdminAppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: desa['status']!,
                    bg: AdminAppTheme.primaryContainer.withAlpha(51),
                    textColor: AdminAppTheme.primary,
                  ),
                  IconButton(
                    tooltip: 'Hapus wisata',
                    onPressed: () => _deleteWisata(desa),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AdminAppTheme.error,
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

  Widget _buildWisataImage(String image) {
    final fallback = Container(
      color: AdminAppTheme.primaryContainer.withAlpha(51),
      child: const Icon(
        Icons.location_city,
        color: AdminAppTheme.primary,
        size: 30,
      ),
    );

    if (image.isEmpty) return fallback;
    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  Future<void> _deleteWisata(Map<String, dynamic> desa) async {
    final id = desa['id']?.toString() ?? '';
    if (id.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus wisata?'),
        content: Text(
          'Data ${desa['name']} akan hilang dari halaman user juga.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    try {
      await Provider.of<DesaDataProvider>(context, listen: false)
          .deleteDesa(id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus wisata')),
      );
    }
  }

  Widget _buildPromoSection(List<Map<String, dynamic>> promos) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Event & Diskon',
            actionLabel: 'Kelola',
            onAction: _showManagePromoSheet,
          ),
          const SizedBox(height: 16),
          ...promos.map((promo) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AdminAppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promo['title']!,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AdminAppTheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        promo['details']!,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AdminAppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  void _showAddWisataSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Wisata Baru',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AdminAppTheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _wisataNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Wisata',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _wisataLocationController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _wisataCategoryController,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  hintText: 'Pantai, Gunung, Budaya, Gili',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _wisataPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga Tiket',
                  hintText: 'Contoh: 25000',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _wisataImageController,
                decoration: const InputDecoration(
                  labelText: 'Gambar (asset path atau URL)',
                  hintText: 'assets/images/... atau https://...',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _wisataDescriptionController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi singkat',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final name = _wisataNameController.text.trim();
                  final location = _wisataLocationController.text.trim();
                  if (name.isNotEmpty && location.isNotEmpty) {
                    final category =
                        _wisataCategoryController.text.trim().isEmpty
                            ? 'Lainnya'
                            : _wisataCategoryController.text.trim();
                    final price = int.tryParse(_wisataPriceController.text
                            .replaceAll(RegExp(r'[^0-9]'), '')) ??
                        0;
                    final image = _wisataImageController.text.trim().isEmpty
                        ? 'assets/images/Wisata Budaya/Desa Adat Sade.jpg'
                        : _wisataImageController.text.trim();
                    final description =
                        _wisataDescriptionController.text.trim();

                    try {
                      await Provider.of<DesaDataProvider>(context,
                              listen: false)
                          .addDesa({
                        'id': DateTime.now().millisecondsSinceEpoch.toString(),
                        'name': name,
                        'location': location,
                        'price': price,
                        'rating': 4.5,
                        'image': image,
                        'category': category,
                        'description': description.isNotEmpty
                            ? description
                            : 'Desa wisata baru dengan pengalaman menarik.',
                        'badge': 'Baru',
                        'status': 'Aktif',
                        'visitors': '0',
                      });
                      _wisataNameController.clear();
                      _wisataLocationController.clear();
                      _wisataCategoryController.clear();
                      _wisataPriceController.clear();
                      _wisataImageController.clear();
                      _wisataDescriptionController.clear();
                      if (mounted) Navigator.pop(context);
                    } catch (_) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Gagal menyimpan wisata')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminAppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Center(child: Text('Simpan Wisata')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showManagePromoSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kelola Event & Diskon',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AdminAppTheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              ...Provider.of<DesaDataProvider>(context, listen: false)
                  .promos
                  .map((promo) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                promo['title']!,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AdminAppTheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                promo['details']!,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AdminAppTheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
              const SizedBox(height: 12),
              TextField(
                controller: _promoTitleController,
                decoration:
                    const InputDecoration(labelText: 'Judul Event / Diskon'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _promoDetailsController,
                decoration: const InputDecoration(labelText: 'Rincian promosi'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final title = _promoTitleController.text.trim();
                  final details = _promoDetailsController.text.trim();
                  if (title.isNotEmpty && details.isNotEmpty) {
                    Provider.of<DesaDataProvider>(context, listen: false)
                        .addPromo({
                      'id': DateTime.now().millisecondsSinceEpoch.toString(),
                      'title': title,
                      'details': details
                    });
                    _promoTitleController.clear();
                    _promoDetailsController.clear();
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminAppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Center(child: Text('Simpan Promo')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
