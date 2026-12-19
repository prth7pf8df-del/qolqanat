import 'package:flutter/material.dart';

/// Qolqanat design tokens. Source of truth: the "Qolqanat" design system
/// (tokens.json). Keep names and values in sync with it.
@immutable
class QColors {
  const QColors({
    required this.surface0,
    required this.surface50,
    required this.surface100,
    required this.line,
    required this.ink,
    required this.inkMuted,
    required this.brand,
    required this.onBrand,
    required this.brandTint,
    required this.brandInk,
    required this.accent,
    required this.verified,
    required this.verifiedTint,
    required this.sponsored,
    required this.sponsoredTint,
    required this.success,
    required this.danger,
    required this.warning,
  });

  final Color surface0;
  final Color surface50;
  final Color surface100;
  final Color line;
  final Color ink;
  final Color inkMuted;
  final Color brand;
  final Color onBrand;
  final Color brandTint;
  final Color brandInk;
  final Color accent;
  final Color verified;
  final Color verifiedTint;
  final Color sponsored;
  final Color sponsoredTint;
  final Color success;
  final Color danger;
  final Color warning;

  static const light = QColors(
    surface0: Color(0xFFFFFFFF),
    surface50: Color(0xFFFAF8F4),
    surface100: Color(0xFFF2EFE8),
    line: Color(0xFFE3DED4),
    ink: Color(0xFF14201D),
    inkMuted: Color(0xFF56625E),
    brand: Color(0xFF0E5A4E),
    onBrand: Color(0xFFFAF8F4),
    brandTint: Color(0xFFDDEFE9),
    brandInk: Color(0xFF0E5A4E),
    accent: Color(0xFFF2A43A),
    verified: Color(0xFF1F5FA8),
    verifiedTint: Color(0xFFE3EDF9),
    sponsored: Color(0xFF6B4E16),
    sponsoredTint: Color(0xFFFBEBD0),
    success: Color(0xFF1E7A46),
    danger: Color(0xFFB3261E),
    warning: Color(0xFFA15C00),
  );

  static const dark = QColors(
    surface0: Color(0xFF0F1715),
    surface50: Color(0xFF121B19),
    surface100: Color(0xFF1A2523),
    line: Color(0xFF2A3633),
    ink: Color(0xFFEEF2EF),
    inkMuted: Color(0xFFA5B1AD),
    brand: Color(0xFF4FB8A0),
    onBrand: Color(0xFF0F1715),
    brandTint: Color(0xFF1D3A34),
    brandInk: Color(0xFF7FD3BE),
    accent: Color(0xFFF2A43A),
    verified: Color(0xFF8DB8EC),
    verifiedTint: Color(0xFF1B2A3D),
    sponsored: Color(0xFFF2C77A),
    sponsoredTint: Color(0xFF3A2E17),
    success: Color(0xFF6FCF97),
    danger: Color(0xFFF2867E),
    warning: Color(0xFFF2C77A),
  );
}

/// 4px spacing scale.
abstract final class QSpace {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
}

abstract final class QRadius {
  static const sm = 8.0;
  static const md = 14.0;
  static const lg = 22.0;
  static const pill = 999.0;
}

/// Motion: presses 120ms, state changes 200ms, sheets and pages 280ms,
/// order timeline 400ms. Callers must check MediaQuery.disableAnimations.
abstract final class QMotion {
  static const press = Duration(milliseconds: 120);
  static const state = Duration(milliseconds: 200);
  static const page = Duration(milliseconds: 280);
  static const timeline = Duration(milliseconds: 400);
  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;

  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.of(context).disableAnimations ? Duration.zero : d;
}

abstract final class QType {
  static const family = 'Onest';
  static const display = TextStyle(fontFamily: family, fontSize: 32, height: 38 / 32, fontWeight: FontWeight.w700);
  static const titleL = TextStyle(fontFamily: family, fontSize: 24, height: 30 / 24, fontWeight: FontWeight.w700);
  static const titleM = TextStyle(fontFamily: family, fontSize: 20, height: 26 / 20, fontWeight: FontWeight.w600);
  static const bodyL = TextStyle(fontFamily: family, fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400);
  static const body = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400);
  static const label = TextStyle(fontFamily: family, fontSize: 14, height: 18 / 14, fontWeight: FontWeight.w600);
  static const caption = TextStyle(fontFamily: family, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500);
}
