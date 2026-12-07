import 'package:flutter/material.dart';

import 'colors.dart';

/// Tipografía del prototipo: "Roboto Flex" con respaldo en Roboto (empaquetada).
const appFont = 'Roboto';

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brick,
      primary: AppColors.brick,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.onGold,
      surface: Colors.white,
      onSurface: AppColors.ink,
      primaryContainer: AppColors.rose,
      onPrimaryContainer: AppColors.wine,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineSoft,
    ),
    scaffoldBackgroundColor: Colors.white,
    fontFamily: appFont,
    splashFactory: InkRipple.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: appFont,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}

/// Estilo de texto base del prototipo (Roboto Flex).
TextStyle txt(double size, {FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double? height, double? spacing}) {
  return TextStyle(
    fontFamily: appFont,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing,
  );
}
