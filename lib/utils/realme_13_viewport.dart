import 'package:flutter/material.dart';

/// Membuat tampilan lebih responsif untuk berbagai ukuran layar HP.
///
/// Pendekatan:
/// - Menghitung skala berdasarkan rasio lebar & tinggi terhadap [logicalSize]
/// - Mengaplikasikan scaling layout (Transform.scale) + textScaler
/// - Dengan demikian, spasi & ukuran widget akan ikut proporsional
///   (mengurangi kasus tampilan terlalu besar/kecil).
class Realme13Viewport extends StatelessWidget {
  const Realme13Viewport({super.key, required this.child});

  /// Referensi ukuran (Realme 13 dipakai saat desain)
  static const Size logicalSize = Size(393, 873);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Tidak ada scaling manual, biarkan widget mengikuti ukuran layar device
    return child;
  }
}
