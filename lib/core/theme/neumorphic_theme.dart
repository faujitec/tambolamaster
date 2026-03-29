import 'package:flutter/material.dart';
import 'package:tambola_master_house/core/constants/app_constants.dart';

ThemeData buildNeumorphicTheme({required bool isDark}) {
  final base = isDark ? AppColors.darkBase : AppColors.base;
  final text = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accentCalled,
    brightness: isDark ? Brightness.dark : Brightness.light,
  ).copyWith(
    surface: base,
    onSurface: text,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: base,
    colorScheme: scheme,
    appBarTheme: AppBarTheme(
      backgroundColor: base,
      foregroundColor: text,
      centerTitle: true,
      elevation: 0,
    ),
    textTheme: Typography.blackMountainView.apply(
      bodyColor: text,
      displayColor: text,
    ),
    iconTheme: IconThemeData(color: text),
    dividerColor: text.withValues(alpha: 0.2),
  );
}

