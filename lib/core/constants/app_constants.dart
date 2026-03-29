import 'package:flutter/material.dart';

/// User-facing names (package id stays `tambola_master_house`).
class AppBranding {
  AppBranding._();

  /// Launcher icon label, [MaterialApp.title], store listing style name.
  static const displayName = 'Tambola Master: Housie & Bingo';

  /// Host tab title — short “Tambola Master” as requested.
  static const hostTabTitle = 'Tambola Master';
}

class AppColors {
  static const base = Color(0xFFE0E5EC);
  static const shadowDark = Color(0xFFA3B1C6);
  static const textPrimary = Color(0xFF2E3440);
  static const accentCalled = Color(0xFF6B8BFF);
  static const accentCalledSoft = Color(0xFFDCE4FF);

  static const darkBase = Color(0xFF20252D);
  static const darkTextPrimary = Color(0xFFE6EBF3);
}

class AppLayout {
  static const neuRadius = 18.0;
  static const neuBlur = 18.0;
  static const neuLightOffset = Offset(-8, -8);
  static const neuDarkOffset = Offset(8, 8);
}

