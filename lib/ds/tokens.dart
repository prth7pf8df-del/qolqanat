import 'package:flutter/material.dart';

/// Qolqanat design tokens, v2 ("Forest").
///
/// Green is the brand accent, not the canvas: forest green for brand
/// surfaces (hero header, splash, icon), primary green for the one main
/// action and active states, accent green for small highlights. Everything
/// else is white, warm off-white and graphite.
@immutable
class QColors {
  const QColors({
    required this.surface0,
    required this.surface50,
    required this.surface100,
    required this.line,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.forest,
    required this.brand,
    required this.brandPressed,
    required this.onBrand,
    required this.brandTint,
    required this.brandInk,
    required this.accent,
    required this.star,
    required this.verified,
    required this.verifiedTint,
    required this.sponsored,
    required this.sponsoredTint,
    required this.success,
    required this.danger,
    required this.dangerTint,
    required this.warning,
    required this.warningTint,
  });

  /// Cards, sheets, inputs.
  final Color surface0;

  /// App background.
  final Color surface50;

  /// Quiet fills: chips, skeletons, segmented controls.
  final Color surface100;
  final Color line;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;

  /// Deep brand green for hero headers, splash and the icon.
  final Color forest;

  /// Primary actions, active navigation, selected states.
  final Color brand;
  final Color brandPressed;
  final Color onBrand;

  /// Pale green for selected backgrounds and soft highlights.
  final Color brandTint;
  final Color brandInk;

  /// Fresh green for small highlights on dark surfaces.
  final Color accent;
  final Color star;

  /// Verification is green-on-pale; paid promotion is amber. They must
  /// never look alike.
  final Color verified;
  final Color verifiedTint;
  final Color sponsored;
  final Color sponsoredTint;
  final Color success;
  final Color danger;
  final Color dangerTint;
  final Color warning;
  final Color warningTint;

  static const light = QColors(
    surface0: Color(0xFFFFFFFF),
    surface50: Color(0xFFF7F8F5),
    surface100: Color(0xFFEFF2EE),
    line: Color(0xFFE2E7E1),
    ink: Color(0xFF202923),
    inkMuted: Color(0xFF5F6B64),
    inkSubtle: Color(0xFF97A29B),
    forest: Color(0xFF123D2B),
    brand: Color(0xFF176B45),
    brandPressed: Color(0xFF0F5637),
    onBrand: Color(0xFFFFFFFF),
    brandTint: Color(0xFFEAF3ED),
    brandInk: Color(0xFF176B45),
    accent: Color(0xFF43A879),
    star: Color(0xFFF2A93B),
    verified: Color(0xFF176B45),
    verifiedTint: Color(0xFFEAF3ED),
    sponsored: Color(0xFF8A5A00),
    sponsoredTint: Color(0xFFFFF1D6),
    success: Color(0xFF1F8A55),
    danger: Color(0xFFC2412D),
    dangerTint: Color(0xFFFCEDEA),
    warning: Color(0xFFA86A12),
    warningTint: Color(0xFFFFF4E0),
  );
}

/// 4px spacing scale.
abstract final class QSpace {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 20.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
  static const s10 = 40.0;

  /// Horizontal page padding.
  static const page = 20.0;
}

abstract final class QRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const pill = 999.0;
}

/// Soft, green-tinted elevation. Cards sit on the off-white canvas with
/// a hairline and this shadow instead of Material elevation.
abstract final class QShadow {
  static const card = [
    BoxShadow(color: Color(0x0D123D2B), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x08123D2B), blurRadius: 4, offset: Offset(0, 1)),
  ];
  static const floating = [
    BoxShadow(color: Color(0x1F123D2B), blurRadius: 32, offset: Offset(0, 12)),
  ];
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
  static const hero = TextStyle(
    fontFamily: family,
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
  );
  static const display = TextStyle(
    fontFamily: family,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );
  static const titleL = TextStyle(
    fontFamily: family,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
  );
  static const titleM = TextStyle(
    fontFamily: family,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );
  static const titleS = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );
  static const bodyL = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );
  static const body = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
  );
  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );
  static const overline = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );
}
