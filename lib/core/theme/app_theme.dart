import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';

import '../../ds/tokens.dart';

/// Colour names used across screens, mapped onto the v2 tokens
/// (lib/ds/tokens.dart). New code can use either.
class AppColors {
  static const _t = QColors.light;
  static const forest = Color(0xFF123D2B);
  static const primary = Color(0xFF176B45);
  static const primaryDark = Color(0xFF0F5637);
  static const secondary = Color(0xFF176B45);
  static const accentGreen = Color(0xFF43A879);
  static const softGreen = Color(0xFFEAF3ED);
  static const mint = Color(0xFFEAF3ED);

  static const bg = Color(0xFFF7F8F5);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEFF2EE);
  static const canvas = Color(0xFFF7F8F5);

  static const text = Color(0xFF202923);
  static const muted = Color(0xFF5F6B64);
  static const inkSoft = Color(0xFF4A564F);
  static const subtle = Color(0xFF97A29B);

  static const border = Color(0xFFE2E7E1);
  static const danger = Color(0xFFC2412D);
  static const success = Color(0xFF1F8A55);
  static const star = Color(0xFFF2A93B);

  /// Icons and links in older screens; kept on brand green.
  static const accent = Color(0xFF176B45);
  static const warning = Color(0xFFA86A12);

  static Color get brandTint => _t.brandTint;
}

class AppTheme {
  static const _f = QType.family;

  static ThemeData get light {
    const c = QColors.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: c.brand,
      brightness: Brightness.light,
    ).copyWith(
      primary: c.brand,
      onPrimary: c.onBrand,
      primaryContainer: c.brandTint,
      onPrimaryContainer: c.forest,
      secondary: c.accent,
      secondaryContainer: c.brandTint,
      onSecondaryContainer: c.forest,
      surface: c.surface0,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerLowest: c.surface0,
      surfaceContainerLow: c.surface50,
      surfaceContainer: c.surface100,
      surfaceContainerHigh: c.surface100,
      surfaceContainerHighest: c.surface100,
      outline: c.line,
      outlineVariant: c.line,
      error: c.danger,
    );
    final field = OutlineInputBorder(
      borderRadius: BorderRadius.circular(QRadius.md),
      borderSide: BorderSide(color: c.line),
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(QRadius.md)),
    );
    const buttonText = TextStyle(
      fontFamily: _f,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _f,
      scaffoldBackgroundColor: c.surface50,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: TextTheme(
        displaySmall: QType.hero.copyWith(color: c.ink),
        headlineLarge: QType.display.copyWith(color: c.ink),
        headlineMedium: QType.titleL.copyWith(color: c.ink),
        headlineSmall: QType.titleL.copyWith(color: c.ink),
        titleLarge: QType.titleM.copyWith(color: c.ink),
        titleMedium: QType.titleS.copyWith(color: c.ink),
        titleSmall: QType.label.copyWith(color: c.ink),
        bodyLarge: QType.bodyL.copyWith(color: c.ink),
        bodyMedium: QType.body.copyWith(color: c.ink),
        bodySmall: QType.caption.copyWith(color: c.inkMuted),
        labelLarge: QType.label.copyWith(color: c.ink),
        labelMedium: QType.caption.copyWith(color: c.ink),
        labelSmall: QType.overline.copyWith(color: c.inkMuted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface50,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.6,
        shadowColor: c.line,
        centerTitle: false,
        titleSpacing: QSpace.page,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        titleTextStyle: QType.titleM.copyWith(
          color: c.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
      iconTheme: IconThemeData(color: c.ink, size: 22),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: c.surface0,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadius.lg),
          side: BorderSide(color: c.line),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.inkMuted,
        titleTextStyle: QType.titleS.copyWith(color: c.ink),
        subtitleTextStyle: QType.body.copyWith(color: c.inkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadius.md),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface0,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: field,
        enabledBorder: field,
        focusedBorder: field.copyWith(
          borderSide: BorderSide(color: c.brand, width: 1.6),
        ),
        errorBorder: field.copyWith(borderSide: BorderSide(color: c.danger)),
        focusedErrorBorder: field.copyWith(
          borderSide: BorderSide(color: c.danger, width: 1.6),
        ),
        labelStyle: QType.body.copyWith(color: c.inkMuted),
        floatingLabelStyle: QType.caption.copyWith(color: c.brand),
        hintStyle: QType.body.copyWith(color: c.inkSubtle),
        prefixIconColor: c.inkMuted,
        suffixIconColor: c.inkMuted,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: c.onBrand,
          disabledBackgroundColor: c.surface100,
          disabledForegroundColor: c.inkSubtle,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size.fromHeight(54),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: c.onBrand,
          disabledBackgroundColor: c.surface100,
          disabledForegroundColor: c.inkSubtle,
          minimumSize: const Size(64, 52),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          backgroundColor: c.surface0,
          side: BorderSide(color: c.line),
          minimumSize: const Size(64, 52),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.brand,
          minimumSize: const Size(48, 44),
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(44, 44),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface0,
        selectedColor: c.forest,
        disabledColor: c.surface100,
        side: BorderSide(color: c.line),
        labelStyle: QType.label.copyWith(color: c.ink),
        secondaryLabelStyle: QType.label.copyWith(color: c.onBrand),
        checkmarkColor: c.onBrand,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: c.forest,
          selectedForegroundColor: c.onBrand,
          side: BorderSide(color: c.line),
          textStyle: QType.label,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onBrand : c.surface0,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.brand : c.line,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.brand : c.inkSubtle,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.brand : null,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.brand,
        linearTrackColor: c.brandTint,
        circularTrackColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface0,
        indicatorColor: c.brandTint,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => QType.caption.copyWith(
            color: s.contains(WidgetState.selected) ? c.brand : c.inkMuted,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.onBrand,
        unselectedLabelColor: c.inkMuted,
        labelStyle: QType.label,
        unselectedLabelStyle: QType.label,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        tabAlignment: TabAlignment.start,
        labelPadding: const EdgeInsets.symmetric(horizontal: 16),
        indicator: BoxDecoration(
          color: c.forest,
          borderRadius: BorderRadius.circular(QRadius.pill),
        ),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.forest,
        contentTextStyle: QType.body.copyWith(color: c.onBrand),
        actionTextColor: c.accent,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadius.md),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface50,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(QRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadius.lg),
        ),
        titleTextStyle: QType.titleM.copyWith(color: c.ink),
        contentTextStyle: QType.body.copyWith(color: c.inkMuted),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface0,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.forest,
        headerForegroundColor: c.onBrand,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Dark mode is not designed yet; the app stays light.
  static ThemeData get dark => light;
}
