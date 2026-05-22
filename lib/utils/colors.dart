import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF00A8CC);
  static const Color primaryLight = Color(0xFFB0E9F5);
  static const Color primaryDark = Color(0xFF0077A3);
  static const Color accent = Color(0xFF3DC9F0);
  static const Color secondary = Color(0xFF3DC9F0);
  static const Color accentSoft = Color(0xFF87D5F9);
  static const Color skyBlue = Color(0xFFE3F7FF);
  static const Color oceanBlue = Color(0xFF0B7EA0);
  static const Color lightBlue = Color(0xFFDDF3FF);
  static const Color background = Color(0xFFF3F9FF);
  static const Color backgroundSoft = Color(0xFFEFF7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFF9FBFF);
  static const Color surfaceGlass = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD9E9F6);
  static const Color white = Colors.white;
  static const Color black = Color(0xFF14253D);
  static const Color darkGrey = Color(0xFF4B5A6A);
  static const Color grey = Color(0xFF7A8BAF);
  static const Color lightGrey = Color(0xFFE7EDF5);
  static const Color error = Color(0xFFF27C6D);
  static const Color warning = Color(0xFFF5A623);
  static const Color success = Color(0xFF4CCF91);
  static const Color shadow = Color(0xFF1B3147);
  static const Color rating = Color(0xFFF7B500);

  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9FE6FF), Color(0xFF00A8CC)],
  );

  static const LinearGradient softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE3F7FF), Color(0xFFF3F9FF)],
  );
}

extension ColorWithValues on Color {
  Color withValues({double alpha = 1.0, int? red, int? green, int? blue}) {
    return Color.fromRGBO(
      red ?? this.red,
      green ?? this.green,
      blue ?? this.blue,
      alpha,
    );
  }
}
