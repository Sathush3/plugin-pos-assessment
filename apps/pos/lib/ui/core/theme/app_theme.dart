import 'package:flutter/material.dart';

import 'package:pos/ui/core/theme/app_colors.dart';

/// Typography hierarchy used throughout the POS interface.
///
/// H1 ≈ 32/40 bold, H2 ≈ 24/32 semibold, Body ≈ 16/24, Caption ≈ 12/16.
const _display = TextStyle(
  fontSize: 32,
  height: 40 / 32,
  fontWeight: FontWeight.bold,
);
const _headline = TextStyle(
  fontSize: 24,
  height: 32 / 24,
  fontWeight: FontWeight.w600,
);
const _title = TextStyle(
  fontSize: 20,
  height: 28 / 20,
  fontWeight: FontWeight.w600,
);
const _body = TextStyle(
  fontSize: 16,
  height: 24 / 16,
  fontWeight: FontWeight.w400,
);
const _bodySmall = TextStyle(
  fontSize: 14,
  height: 20 / 14,
  fontWeight: FontWeight.w400,
);
const _caption = TextStyle(
  fontSize: 12,
  height: 16 / 12,
  fontWeight: FontWeight.w400,
);
const _labelLarge = TextStyle(
  fontSize: 16,
  height: 24 / 16,
  fontWeight: FontWeight.w600,
);
const _labelMedium = TextStyle(
  fontSize: 14,
  height: 20 / 14,
  fontWeight: FontWeight.w500,
);

/// The PLUGIN POS Material 3 design system.
///
/// Dark and light themes use the same semantic color roles and component
/// styling.
abstract final class PosTheme {
  static const _primary = Color(0xFF00BCD4);
  static const _error = Color(0xFFEF4444);
  static const _radiusSmall = 8.0;
  static const _radiusMedium = 12.0;

  static const _textTheme = TextTheme(
    displayMedium: _display,
    headlineMedium: _headline,
    titleLarge: _title,
    bodyLarge: _body,
    bodyMedium: _body,
    bodySmall: _bodySmall,
    labelLarge: _labelLarge,
    labelMedium: _labelMedium,
    labelSmall: _caption,
  );

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _primary,
      onPrimary: Color(0xFF002E33),
      primaryContainer: Color(0xFF004E59),
      onPrimaryContainer: Color(0xFFA6EDF6),
      secondary: _primary,
      onSecondary: Color(0xFF002E33),
      secondaryContainer: Color(0xFF004E59),
      onSecondaryContainer: Color(0xFFA6EDF6),
      tertiary: Color(0xFF4DD0E1),
      onTertiary: Color(0xFF002E33),
      tertiaryContainer: Color(0xFF004E59),
      onTertiaryContainer: Color(0xFFA6EDF6),
      error: _error,
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF7F1D1D),
      onErrorContainer: Color(0xFFFECACA),
      surface: Color(0xFF121820),
      onSurface: Color(0xFFFFFFFF),
      onSurfaceVariant: Color(0xFF9CA3AF),
      surfaceContainerLowest: Color(0xFF0B0F14),
      surfaceContainerLow: Color(0xFF121820),
      surfaceContainer: Color(0xFF1A2027),
      surfaceContainerHigh: Color(0xFF1E232B),
      surfaceContainerHighest: Color(0xFF262C34),
      outline: Color(0xFF3A414B),
      outlineVariant: Color(0xFF2A3038),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFFFFFFF),
      onInverseSurface: Color(0xFF1F2937),
      inversePrimary: Color(0xFF006875),
      surfaceTint: _primary,
    );
    return _base(scheme, AppColors.dark);
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _primary,
      onPrimary: Color(0xFF002E33),
      primaryContainer: Color(0xFFA6EDF6),
      onPrimaryContainer: Color(0xFF00363C),
      secondary: _primary,
      onSecondary: Color(0xFF002E33),
      secondaryContainer: Color(0xFFA6EDF6),
      onSecondaryContainer: Color(0xFF00363C),
      tertiary: Color(0xFF0097A7),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFA6EDF6),
      onTertiaryContainer: Color(0xFF00363C),
      error: _error,
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF991B1B),
      surface: Color(0xFFF5F7FA),
      onSurface: Color(0xFF1F2937),
      onSurfaceVariant: Color(0xFF6B7280),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF5F7FA),
      surfaceContainer: Color(0xFFEFF1F5),
      surfaceContainerHigh: Color(0xFFE9ECF1),
      surfaceContainerHighest: Color(0xFFE2E5EA),
      outline: Color(0xFFCBD5E1),
      outlineVariant: Color(0xFFE2E8F0),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF1F2937),
      onInverseSurface: Color(0xFFF9FAFB),
      inversePrimary: Color(0xFF00BCD4),
      surfaceTint: _primary,
    );
    return _base(scheme, AppColors.light);
  }

  static ThemeData _base(ColorScheme scheme, AppColors appColors) {
    final isDark = scheme.brightness == Brightness.dark;
    final divider = scheme.outlineVariant;
    final inputFill = isDark
        ? scheme.surfaceContainerHighest
        : scheme.surfaceContainerHighest.withValues(alpha: 0.55);
    final focusColor = scheme.primary.withValues(alpha: 0.35);
    final radiusSmall = BorderRadius.circular(_radiusSmall);
    final radiusMedium = BorderRadius.circular(_radiusMedium);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      extensions: [appColors],
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      canvasColor: scheme.surface,
      textTheme: _textTheme,
      dividerColor: divider,
      focusColor: focusColor,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radiusMedium,
          side: BorderSide(color: divider),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
          disabledForegroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: radiusSmall),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: radiusSmall),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: radiusSmall),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radiusSmall),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: radiusSmall,
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusSmall,
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusSmall,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radiusSmall,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radiusSmall,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary.withValues(alpha: 0.4)
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? const Color(0xFF1E232B) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radiusMedium),
        titleTextStyle: _textTheme.headlineMedium?.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF1E232B)
            : const Color(0xFF1F2937),
        contentTextStyle: _textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: radiusSmall,
          side: BorderSide(color: divider),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        elevation: 2,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: _textTheme.bodyMedium,
      ),
    );
  }
}
