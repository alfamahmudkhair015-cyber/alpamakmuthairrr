import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

class _DesaDetailScreenState extends State<DesaDetailScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final rawPrice = widget.desaData['harga_tiket'] ??
        widget.desaData['price'] ??
        widget.desaData['pricePerPerson'] ??
        75000;
    final price = rawPrice is String
        ? int.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9]'), '')) ?? 75000
        : (rawPrice as num).toInt();
    final clampedPrice = price < 75000 ? 75000 : price;

    final name = widget.desaData['nama']?.toString() ??
        widget.desaData['name']?.toString() ??
        'Desa Wisata';
    final location = widget.desaData['lokasi']?.toString() ??
        widget.desaData['location']?.toString() ??
        'Lombok, Indonesia';
    final description = widget.desaData['deskripsi']?.toString() ??
        widget.desaData['description']?.toString() ??
        'Nikmati pengalaman wisata terbaik dengan pemandangan indah, budaya lokal, dan layanan lengkap.';
    final rating = widget.desaData['rating'] is num
        ? (widget.desaData['rating'] as num).toDouble()
        : double.tryParse(widget.desaData['rating']?.toString() ?? '') ?? 4.8;
    final reviews = widget.desaData['reviews']?.toString() ?? '248';
    final imageUrl = widget.desaData['image_url']?.toString() ?? '';
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1619),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          _HeroImage(imageUrl: imageUrl),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.22),
                  const Color(0xFF0E1619),
                ],
                stops: const [0.0, 0.45, 0.95],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _GlassIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 192),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding:
                          EdgeInsets.only(bottom: bottomPadding + 160, top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  size: 14, color: Color(0xFF2DD8FF)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  location,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              _InfoBadge(
                                label: 'Rating',
                                value: rating.toStringAsFixed(1),
                              ),
                              const SizedBox(width: 10),
                              _InfoBadge(
                                label: 'Ulasan',
                                value: '$reviews review',
                              ),
                              const SizedBox(width: 10),
                              _InfoBadge(
                                label: 'Harga',
                                value: _formatCurrency(clampedPrice),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: Colors.white70,
                              height: 1.8,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _AmenitiesRow(
                            amenities: const [
                              _AmenityItemData(
                                icon: Icons.directions_car_rounded,
                                title: 'Transport',
                                subtitle: 'Private',
                              ),
                              _AmenityItemData(
                                icon: Icons.hotel_rounded,
                                title: 'Hotel',
                                subtitle: 'Nyaman',
                              ),
                              _AmenityItemData(
                                icon: Icons.person_rounded,
                                title: 'Pemandu',
                                subtitle: 'Wisata',
                              ),
                              _AmenityItemData(
                                icon: Icons.confirmation_number_rounded,
                                title: 'Tiket',
                                subtitle: 'Wisata',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomBar(
              hargaMulai: clampedPrice,
              onBooking: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingScreen(
                    desaId: widget.desaId,
                    desaNama: name,
                    hargaTiket: clampedPrice,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return 'IDR $buffer';
  }
}

class _HeroImage extends StatelessWidget {
  final String imageUrl;
  const _HeroImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.56,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            imageUrl.startsWith('http')
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fallbackImage(),
                  )
                : Image.asset(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fallbackImage(),
                  )
          else
            Container(color: const Color(0xFF121B1F)),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.02),
                  Colors.black.withOpacity(0.55),
                  const Color(0xFF0E1619),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackImage() {
    return Container(
      color: const Color(0xFF121B1F),
      child: const Center(
        child: Icon(
          Icons.landscape_rounded,
          color: Colors.white38,
          size: 70,
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final String value;
  const _InfoBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                color: Colors.white54,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmenityItemData extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _AmenityItemData(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }
}

class _AmenitiesRow extends StatelessWidget {
  final List<_AmenityItemData> amenities;
  const _AmenitiesRow({required this.amenities});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: amenities,
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int hargaMulai;
  final VoidCallback? onBooking;
  const _BottomBar({required this.hargaMulai, this.onBooking});

  String get _formattedPrice {
    final s = hargaMulai.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return 'IDR ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0E1619).withOpacity(0.98),
        border: const Border(top: BorderSide(color: Color(0x15FFFFFF))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Mulai dari',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formattedPrice,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: onBooking,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00AFD1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        'Booking Sekarang',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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
    );
  }
}
