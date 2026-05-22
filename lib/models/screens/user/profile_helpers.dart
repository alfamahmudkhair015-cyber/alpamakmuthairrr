import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:desa_wisata/utils/colors.dart';

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _card = Color(0xFF0B3B35);
const _cb = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _tp = Color(0xFFFFFFFF);
const _td = Color(0xFF8FA7A0);

Widget buildTopBar(BuildContext context, String title) {
  return SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _emerald.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _cb, width: 1),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: _emerald, size: 17),
          ),
        ),
        const SizedBox(width: 14),
        Text(title,
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w800, color: _tp)),
      ]),
    ),
  );
}

Widget buildSectionLabel(String label) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
    child: Text(label.toUpperCase(),
        style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _td,
            letterSpacing: 1.2)),
  );
}
