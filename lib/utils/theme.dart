import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Brand Color Palette
const Color primaryColor = Color(0xFF80409B); // Lush Heritage Purple
const Color secondaryColor = Color(0xFF835500); // Earthy Sienna
const Color backgroundColor = Color(0xFFFFF7FB); // Soft Silk White
const Color surfaceColor = Color(0xFFFBF0F9); // Delicate Lavender Mist
const Color secondaryContainer = Color(0xFFD4B9D6); // Muted Orchid
const Color textPrimary = Color(0xFF1F1A20); // Deep Obsidian
const Color textSecondary = Color(0xFF635965); // Smokey Quartz
const Color outlineVariant = Color(0xFFE2D1E4); // Platinum Rose

final ThemeData lankaFashionTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: primaryColor,
    primary: primaryColor,
    secondary: secondaryColor,
    surface: backgroundColor,
    onPrimary: Colors.white,
    onSurface: textPrimary,
    outline: outlineVariant,
  ),
  scaffoldBackgroundColor: backgroundColor,
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: GoogleFonts.playfairDisplay(
      color: primaryColor,
      fontSize: 20,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.2,
    ),
    iconTheme: const IconThemeData(color: primaryColor),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.playfairDisplay(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: textPrimary,
    ),
    displayMedium: GoogleFonts.playfairDisplay(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: textPrimary,
    ),
    displaySmall: GoogleFonts.playfairDisplay(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: textPrimary,
    ),
    bodyLarge: GoogleFonts.poppins(
      fontSize: 16,
      color: textPrimary,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: GoogleFonts.poppins(
      fontSize: 14,
      color: textSecondary,
      height: 1.5,
    ),
    labelMedium: GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      letterSpacing: 1.5,
    ),
    labelSmall: GoogleFonts.poppins(
      fontSize: 11,
      color: textSecondary,
      letterSpacing: 0.5,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      textStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: outlineVariant.withValues(alpha: 0.5)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: outlineVariant.withValues(alpha: 0.5)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: primaryColor, width: 1.5),
    ),
    hintStyle: GoogleFonts.poppins(
        color: textSecondary.withValues(alpha: 0.4), fontSize: 14),
  ),
  dividerTheme: DividerThemeData(
    color: outlineVariant.withValues(alpha: 0.5),
    thickness: 1,
    space: 1,
  ),
);
