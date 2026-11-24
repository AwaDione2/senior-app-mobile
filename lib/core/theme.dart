import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens — "Direction C" (style WhatsApp), validated on the design
/// canvas at https://claude.ai/artifact/XaScspC5f15nXVjJhaFWEn after the
/// original ivory/teal/serif look read as too "gaie" for this audience.
/// Keep this file as the single source of truth for colors/type —
/// screens should never hardcode a hex value.
class AppColors {
  AppColors._();

  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF);
  /// Flat tinted surface for a card that should read as a notch below
  /// pure white (e.g. the "next activity" card) without a border.
  static const surfaceMuted = Color(0xFFF7F8F6);
  static const ink = Color(0xFF111B21);
  static const mutedText = Color(0xFF667781);
  static const border = Color(0xFFECECEC);
  static const borderStrong = Color(0xFFE2E2E2);
  static const primary = Color(0xFF00A884);
  static const accent = Color(0xFF00A884);
  /// Light green tag/pill background used behind a category label
  /// (content tags, post tags, activity tags) — same tint as the Audio
  /// content-format circle, echoing WhatsApp's own "Toutes" filter chip.
  static const tagBg = Color(0xFFD9F2E3);
  static const pendingBg = Color(0xFFFBEBD2);
  static const pendingText = Color(0xFF8A5A12);
  static const errorBg = Color(0xFFF6D9D3);
  static const errorText = Color(0xFF8A2E1D);

  /// Tinted circle + icon pairs behind a content/activity row, keyed by
  /// content format — matches the mint/blue/violet set from the canvas.
  static const circleAudioBg = Color(0xFFD9F2E3);
  static const circleAudioIcon = Color(0xFF1DA851);
  static const circleArticleBg = Color(0xFFD8E7FB);
  static const circleArticleIcon = Color(0xFF2F7FD6);
  static const circleProgrammeBg = Color(0xFFE6DEFB);
  static const circleProgrammeIcon = Color(0xFF6F42C1);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final sans = GoogleFonts.publicSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      textTheme: sans.copyWith(
        headlineSmall: sans.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: AppColors.ink,
        ),
        headlineMedium: sans.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: AppColors.ink,
        ),
        bodyMedium: sans.bodyMedium?.copyWith(color: AppColors.ink),
        bodySmall: sans.bodySmall?.copyWith(color: AppColors.mutedText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          textStyle: sans.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: sans.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  /// A SnackBar for error feedback — the warm red/clay pairing used
  /// everywhere else an error shows (see AppColors.errorBg/errorText),
  /// instead of the theme's neutral default (dark ink, for confirmations
  /// like "Publication signalée").
  static SnackBar errorSnackBar(String message) {
    return SnackBar(
      backgroundColor: AppColors.errorBg,
      content: Text(message, style: const TextStyle(color: AppColors.errorText)),
    );
  }
}
