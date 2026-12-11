import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF0A2D16);

  static const forest = Color(0xFF093E22);

  static const deepForest = Color(0xFF116335);

  static const primary = Color(0xFF3EBE73);

  static const primaryLight = Color(0xFF4BC37C);

  static const softGreen = Color(0xFF5FC989);

  static const mint = Color(0xFFA3E0B7);

  static const background = Color(0xFFF2FAF4);

  static const pale = Color(0xFFDEF5E3);

  static const paleAlt = Color(0xFFEEFBF2);

  // Darkened from #5C8A70: the old value was only 3.4:1 on pale and 3.9:1 on
  // white, below the 4.5:1 WCAG AA minimum for the body/helper text it
  // styles. This shade passes AA on pale, white, background and paleAlt.
  static const muted = Color(0xFF336F52);

  static const surface = Color(0xFFFFFFFF);

  // Darkened from #C62828: as text on its own 14% status-chip tint it was
  // 4.50:1 — exactly at the AA limit with no margin. This shade keeps the
  // same red family with comfortable margin on white, pale and its tint.
  static const danger = Color(0xFFB71C1C);

  // Darkened from #F57C00 (2.4:1 on its own tint) so warning text such as
  // the UNPAID status chip passes AA on white and on its tinted chip.
  static const warning = Color(0xFF9C4F00);
  static const success = Color(0xFF116335);

  /// Text-safe variant of [primary] for use on light surfaces. [primary]
  /// itself is only ~2.2:1 on the app background, so display headings that
  /// use a green accent line use this token (5.6:1 on background) instead.
  static const primaryText = Color(0xFF177245);

  static const accent = primary;

  static const primaryDark = forest;
}

abstract final class AppRadius {
  static const card = 22.0;
  static const field = 14.0;
  static const chip = 12.0;
  static const pill = 999.0;
}

abstract final class AppTheme {
  static const String displayFont = 'ArchivoBlack';
  static const String bodyFont = 'PlusJakartaSans';

  static TextStyle display({
    double size = 40,
    Color color = AppColors.ink,
    double height = 0.98,
    double letterSpacing = -1.4,
  }) => TextStyle(
    fontFamily: displayFont,
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle eyebrow({Color color = AppColors.ink, double size = 11}) =>
      TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: 1.7,
        height: 1.2,
      );

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.ink,
      secondary: AppColors.deepForest,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.forest,
      error: AppColors.danger,
      onError: Colors.white,
      // Tooltip (and any other inverse-surface widget) defaults would
      // otherwise use the baseline scheme's purple-gray #322F35, which
      // clashes with the green palette. Pin it to the app ink.
      inverseSurface: AppColors.ink,
      onInverseSurface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: bodyFont,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          fontFamily: bodyFont,
          color: AppColors.ink,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        iconTheme: const IconThemeData(color: AppColors.ink),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.pale,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paleAlt,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        titleTextStyle: display(size: 22, color: AppColors.forest),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paleAlt,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: const TextStyle(
          fontFamily: bodyFont,
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        floatingLabelStyle: const TextStyle(
          fontFamily: bodyFont,
          color: AppColors.deepForest,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        hintStyle: const TextStyle(
          fontFamily: bodyFont,
          color: AppColors.muted,
          fontWeight: FontWeight.w500,
        ),
        helperStyle: const TextStyle(
          fontFamily: bodyFont,
          color: AppColors.muted,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        // Mint was 1.5:1 against the white field fill, so empty fields had
        // almost invisible boundaries. Muted passes 3:1 (non-text) on every
        // light surface fields sit on.
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: const BorderSide(color: AppColors.muted, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: const BorderSide(color: AppColors.muted, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: const BorderSide(color: AppColors.forest, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          side: const BorderSide(color: AppColors.ink, width: 1.8),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forest,
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.pale,
        selectedColor: AppColors.primary,
        side: BorderSide.none,
        labelStyle: const TextStyle(
          fontFamily: bodyFont,
          color: AppColors.forest,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
      ),
      switchTheme: SwitchThemeData(
        // The unselected thumb was white on a mint track (1.5:1): the thumb
        // was nearly invisible against its own track. A deepForest thumb and
        // a deepForest outline around the unselected track keep both the
        // thumb and the track boundary perceivable.
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.deepForest,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.forest
              : AppColors.mint,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : AppColors.deepForest,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.forest
              : AppColors.muted,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(
          fontFamily: bodyFont,
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.forest,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.deepForest,
        textColor: AppColors.forest,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.muted,
        thickness: 1,
        space: 1,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: displayFont,
          fontSize: 42,
          height: 0.98,
          letterSpacing: -1.6,
          color: AppColors.ink,
        ),
        displayMedium: TextStyle(
          fontFamily: displayFont,
          fontSize: 34,
          height: 1,
          letterSpacing: -1.2,
          color: AppColors.ink,
        ),
        displaySmall: TextStyle(
          fontFamily: displayFont,
          fontSize: 27,
          height: 1.04,
          letterSpacing: -0.8,
          color: AppColors.ink,
        ),
        headlineLarge: TextStyle(
          fontFamily: displayFont,
          fontSize: 24,
          height: 1.08,
          letterSpacing: -0.6,
          color: AppColors.ink,
        ),
        headlineMedium: TextStyle(
          fontFamily: displayFont,
          fontSize: 19,
          height: 1.14,
          letterSpacing: -0.4,
          color: AppColors.ink,
        ),
        titleLarge: TextStyle(
          fontFamily: bodyFont,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          letterSpacing: -0.2,
        ),
        titleSmall: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.deepForest,
        ),
        bodyLarge: TextStyle(
          fontFamily: bodyFont,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          height: 1.5,
          color: AppColors.forest,
        ),
        bodyMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          height: 1.5,
          color: AppColors.forest,
        ),
        bodySmall: TextStyle(
          fontFamily: bodyFont,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.45,
          color: AppColors.muted,
        ),
        labelLarge: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        labelMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: AppColors.muted,
        ),
      ),
    );
  }
}
