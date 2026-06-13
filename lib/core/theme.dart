import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Palet Warna Utama (Kesan Sejarah & Elegan)
  static const Color mataramGold = Color(0xFFC6A664); // Emas klasik Mataram
  static const Color colonialRed = Color(0xFF8B0000); // Merah darah / Perang
  static const Color vintagePaper = Color(
    0xFFF4ECD8,
  ); // Latar belakang ala kertas kuno
  static const Color darkIron = Color(
    0xFF2C3539,
  ); // Warna besi/senjata, untuk teks utama
  static const Color primaryBackground = Color(0xFFFAFAFA); // Background bersih

  // Gaya Teks Global (Menggunakan Google Fonts)
  static TextStyle headlineStyle = GoogleFonts.playfairDisplay(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: darkIron,
  );

  static TextStyle bodyStyle = GoogleFonts.lora(
    fontSize: 16,
    color: darkIron.withOpacity(0.8),
  );

  // Template Tombol Elegan
  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: colonialRed,
    foregroundColor: Colors.white,
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  );
}
