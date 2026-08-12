import 'package:flutter/material.dart';

/// Semantic colors for the PLUGIN POS visual system.
///
/// Exposed through [ThemeData.extensions] for use by feature widgets.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  /// Semantic success color (availability, positive feedback).
  final Color success;

  /// Success-tinted container (badges, banners).
  final Color successContainer;

  /// Foreground on [successContainer].
  final Color onSuccessContainer;

  /// Semantic warning color (invalid cart, pending states).
  final Color warning;

  /// Warning-tinted container (invalid-cart banner).
  final Color warningContainer;

  /// Foreground on [warningContainer].
  final Color onWarningContainer;

  /// Semantic colors for the dark theme.
  static const dark = AppColors(
    success: Color(0xFF22C55E),
    successContainer: Color(0x1422C55E),
    onSuccessContainer: Color(0xFF86EFAC),
    warning: Color(0xFFF59E0B),
    warningContainer: Color(0x14F59E0B),
    onWarningContainer: Color(0xFFFBBF24),
  );

  /// Semantic colors for the light theme.
  static const light = AppColors(
    success: Color(0xFF16A34A),
    successContainer: Color(0x1422C55E),
    onSuccessContainer: Color(0xFF166534),
    warning: Color(0xFFD97706),
    warningContainer: Color(0x14F59E0B),
    onWarningContainer: Color(0xFF92400E),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}
