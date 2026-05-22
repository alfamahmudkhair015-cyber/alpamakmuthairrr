import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:desa_wisata/utils/colors.dart';
import 'package:desa_wisata/models/screens/user/booking_screen.dart';

class DesaDetailScreen extends StatefulWidget {
  final String desaId;
  final Map<String, dynamic> desaData;

  const DesaDetailScreen({
    super.key,
    required this.desaId,
    required this.desaData,
  });

  @override
  State<DesaDetailScreen> createState() => _DesaDetailScreenState();
}

class _DesaDetailScreenState extends State<DesaDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _backBtnController;

  @override
  void initState() {
    super.initState();
    _backBtnController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _backBtnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rating = widget.desaData['rating'] ?? 4.8;
    final rawPrice = widget.desaData['harga_tiket'] ??
        widget.desaData['pricePerPerson'] ??
        25000;
    final price = rawPrice is String
        ? int.tryParse(rawPrice.toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
            25000
        : rawPrice as int;
    final location =
        widget.desaData['lokasi'] ?? widget.desaData['location'] ?? 'Indonesia';
    final description = widget.desaData['deskripsi'] ??
        widget.desaData['description'] ??
        'Desa wisata yang indah dengan pemandangan alam yang menakjubkan dan budaya yang masih lestari. Nikmati pengalaman berharga bersama keluarga.';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildBackButton(
                    onTap: () => Navigator.pop(context),
                  ),
                  _iconButton(
                    icon: Icons.share,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              child: SizedBox(
                height: 320,
                width: double.infinity,
                child: Image.asset(
                  widget.desaData['image_url'] as String,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                ),
                child: Container(
                  margin: const EdgeInsets.only(top: 24),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(34),
                      topRight: Radius.circular(34),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.desaData['nama'] as String? ??
                                        'Desa Wisata',
                                    style: GoogleFonts.poppins(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on,
                                          size: 16, color: AppColors.primary),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          location,
                                          style: GoogleFonts.poppins(
                                              color: AppColors.grey),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: AppColors.primary, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    rating.toString(),
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _infoBlock(
                                'Open',
                                widget.desaData['jam_buka'] as String? ??
                                    '08:00 - 18:00'),
                            _infoBlock('Price',
                                'Rp ${NumberFormat.decimalPattern('id').format(price)}'),
                            _infoBlock('People', '2 pax'),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Description',
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          description,
                          style: GoogleFonts.poppins(
                              height: 1.6, color: AppColors.darkGrey),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Facilities',
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _facilityChip('Parking'),
                            _facilityChip('Wi-Fi'),
                            _facilityChip('Guide'),
                            _facilityChip('Restaurant'),
                          ],
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.card,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'From',
                      style: GoogleFonts.poppins(
                          color: AppColors.grey, fontSize: 12),
                    ),
                    Text(
                      'Rp ${NumberFormat.decimalPattern('id').format(price)}',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingScreen(
                          desaId: widget.desaId,
                          desaNama: widget.desaData['nama'] as String? ??
                              'Desa Wisata',
                          hargaTiket: price,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                  ),
                  child: Text(
                    'Booking Now',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTapDown: (_) {
        _backBtnController.forward();
      },
      onTapUp: (_) {
        _backBtnController.reverse();
        onTap();
      },
      onTapCancel: () {
        _backBtnController.reverse();
      },
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.92).animate(CurvedAnimation(
            parent: _backBtnController, curve: Curves.easeInOut)),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: const Center(
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.black,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconButton({required IconData icon, required VoidCallback onTap}) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Icon(icon, color: AppColors.black, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _infoBlock(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    GoogleFonts.poppins(color: AppColors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _facilityChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Text(label, style: GoogleFonts.poppins(color: AppColors.grey)),
    );
  }
}
