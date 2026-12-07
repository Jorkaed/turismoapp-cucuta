import 'package:flutter/material.dart';

/// Paleta de colores tomada del prototipo de Figma Make ("TurismoApp Rutas Patrimoniales").
/// Inspirada en el ladrillo, el vino y el dorado de la arquitectura patrimonial de Cúcuta.
abstract final class AppColors {
  // Marca
  static const brick = Color(0xFFA83636); // primario (botones, acentos)
  static const brickDark = Color(0xFF8E2B2B); // hover / pressed
  static const wine = Color(0xFF6B2427); // titulares, tarjeta destacada
  static const gold = Color(0xFFC9A24A); // secundario (pines, logros)
  static const goldInk = Color(0xFF6E4F0E); // texto sobre fondos dorados claros
  static const onGold = Color(0xFF2B1D03);

  // Superficies
  static const blush = Color(0xFFF7EEEE);
  static const blushStrong = Color(0xFFF0E1E0);
  static const rose = Color(0xFFFFDAD6); // contenedor tonal
  static const navBackground = Color(0xFFFCF5F4);
  static const sourceBackground = Color(0xFFFBF6EA); // tarjeta "Fuente"
  static const placeholderBackground = Color(0xFFFBF5E6);
  static const activeStopBackground = Color(0xFFFBF3E1);
  static const offlineBackground = Color(0xFFF3E8E6);
  static const offlineForeground = Color(0xFF4A3735);

  // Texto y bordes
  static const ink = Color(0xFF231919);
  static const inkMuted = Color(0xFF534341);
  static const outline = Color(0xFF857371);
  static const outlineSoft = Color(0xFFE6D6D4);

  // Estados
  static const disabledBackground = Color(0xFFE9DFDE);
  static const disabledForeground = Color(0xFF8F8180);
  static const snackBackground = Color(0xFF392E2D);
  static const snackForeground = Color(0xFFFBEEEC);
  static const snackAction = Color(0xFFFFB4AB);
  static const locationBlue = Color(0xFF1A73E8);
}
