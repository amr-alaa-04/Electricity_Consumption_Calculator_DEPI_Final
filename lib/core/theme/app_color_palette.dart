import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Context-aware palette for the design tokens in [AppColors].
///
/// The static [AppColors] values remain the light-theme source of truth.
final class AppColorPalette extends ThemeExtension<AppColorPalette> {
  const AppColorPalette(this._colors);

  static const light = AppColorPalette({
    'primary': AppColors.primary,
    'onPrimary': AppColors.onPrimary,
    'primaryContainer': AppColors.primaryContainer,
    'onPrimaryContainer': AppColors.onPrimaryContainer,
    'inversePrimary': AppColors.inversePrimary,
    'secondary': AppColors.secondary,
    'onSecondary': AppColors.onSecondary,
    'secondaryContainer': AppColors.secondaryContainer,
    'onSecondaryContainer': AppColors.onSecondaryContainer,
    'tertiary': AppColors.tertiary,
    'onTertiary': AppColors.onTertiary,
    'tertiaryContainer': AppColors.tertiaryContainer,
    'onTertiaryContainer': AppColors.onTertiaryContainer,
    'error': AppColors.error,
    'onError': AppColors.onError,
    'errorContainer': AppColors.errorContainer,
    'onErrorContainer': AppColors.onErrorContainer,
    'background': AppColors.background,
    'onBackground': AppColors.onBackground,
    'surface': AppColors.surface,
    'surfaceDim': AppColors.surfaceDim,
    'surfaceBright': AppColors.surfaceBright,
    'surfaceContainerLowest': AppColors.surfaceContainerLowest,
    'surfaceContainerLow': AppColors.surfaceContainerLow,
    'surfaceContainer': AppColors.surfaceContainer,
    'surfaceContainerHigh': AppColors.surfaceContainerHigh,
    'surfaceContainerHighest': AppColors.surfaceContainerHighest,
    'surfaceVariant': AppColors.surfaceVariant,
    'surfaceTint': AppColors.surfaceTint,
    'onSurface': AppColors.onSurface,
    'onSurfaceVariant': AppColors.onSurfaceVariant,
    'inverseSurface': AppColors.inverseSurface,
    'inverseOnSurface': AppColors.inverseOnSurface,
    'outline': AppColors.outline,
    'outlineVariant': AppColors.outlineVariant,
    'primaryFixed': AppColors.primaryFixed,
    'primaryFixedDim': AppColors.primaryFixedDim,
    'onPrimaryFixed': AppColors.onPrimaryFixed,
    'onPrimaryFixedVariant': AppColors.onPrimaryFixedVariant,
    'secondaryFixed': AppColors.secondaryFixed,
    'secondaryFixedDim': AppColors.secondaryFixedDim,
    'onSecondaryFixed': AppColors.onSecondaryFixed,
    'onSecondaryFixedVariant': AppColors.onSecondaryFixedVariant,
    'tertiaryFixed': AppColors.tertiaryFixed,
    'tertiaryFixedDim': AppColors.tertiaryFixedDim,
    'onTertiaryFixed': AppColors.onTertiaryFixed,
    'onTertiaryFixedVariant': AppColors.onTertiaryFixedVariant,
    'success': AppColors.success,
    'warning': AppColors.warning,
    'warningContainer': AppColors.secondaryContainer,
    'onWarning': AppColors.onSecondaryContainer,
    'errorContainerLow': AppColors.errorContainer,
    'onErrorContainerLow': AppColors.onErrorContainer,
    // Light-mode button styles continue to use the existing light tokens.
    'buttonPrimaryBackground': AppColors.primaryContainer,
    'buttonPrimaryForeground': AppColors.onPrimary,
    'buttonSecondaryBackground': AppColors.secondaryContainer,
    'buttonSecondaryForeground': AppColors.primaryContainer,
    'buttonOutlinedForeground': AppColors.primaryContainer,
    'buttonOutlinedBorder': AppColors.secondary,
    'buttonDisabledBackground': AppColors.onSurface,
    'buttonDisabledForeground': AppColors.onSurface,
  });

  static const dark = AppColorPalette({
    'primary': Color(0xFF92D4BA),
    'onPrimary': Color(0xFF17231E),
    'primaryContainer': Color(0xFF30453D),
    'onPrimaryContainer': Color(0xFFE5F5EB),
    'inversePrimary': Color(0xFF7ED7B8),
    'secondary': Color(0xFF7ED7B8),
    'onSecondary': Color(0xFF17231E),
    'secondaryContainer': Color(0xFF1F2D27),
    'onSecondaryContainer': Color(0xFFE5F5EB),
    'tertiary': Color(0xFF263831),
    'onTertiary': Color(0xFFE5F5EB),
    'tertiaryContainer': Color(0xFF30453D),
    'onTertiaryContainer': Color(0xFFB2C7BE),
    'error': Color(0xFFFF8A80),
    'onError': Color(0xFF17231E),
    'errorContainer': Color(0xFF3B2525),
    'onErrorContainer': Color(0xFFFFB4AB),
    'background': Color(0xFF17231E),
    'onBackground': Color(0xFFE5F5EB),
    'surface': Color(0xFF263831),
    'surfaceDim': Color(0xFF17231E),
    'surfaceBright': Color(0xFF30453D),
    'surfaceContainerLowest': Color(0xFF263831),
    'surfaceContainerLow': Color(0xFF1F2D27),
    'surfaceContainer': Color(0xFF263831),
    'surfaceContainerHigh': Color(0xFF30453D),
    'surfaceContainerHighest': Color(0xFF30453D),
    'surfaceVariant': Color(0xFF1F2D27),
    'surfaceTint': Color(0xFF92D4BA),
    'onSurface': Color(0xFFE5F5EB),
    'onSurfaceVariant': Color(0xFFB2C7BE),
    'inverseSurface': Color(0xFFE5F5EB),
    'inverseOnSurface': Color(0xFF17231E),
    'outline': Color(0xFF52635B),
    'outlineVariant': Color(0xFF52635B),
    'primaryFixed': Color(0xFF92D4BA),
    'primaryFixedDim': Color(0xFF92D4BA),
    'onPrimaryFixed': Color(0xFF17231E),
    'onPrimaryFixedVariant': Color(0xFF1F2D27),
    'secondaryFixed': Color(0xFF7ED7B8),
    'secondaryFixedDim': Color(0xFF7ED7B8),
    'onSecondaryFixed': Color(0xFF17231E),
    'onSecondaryFixedVariant': Color(0xFF1F2D27),
    'tertiaryFixed': Color(0xFF30453D),
    'tertiaryFixedDim': Color(0xFF263831),
    'onTertiaryFixed': Color(0xFFE5F5EB),
    'onTertiaryFixedVariant': Color(0xFFB2C7BE),
    'success': Color(0xFF62C58F),
    'warning': Color(0xFFF2B84B),
    'warningContainer': Color(0xFF3A3020),
    'onWarning': Color(0xFFF2B84B),
    'errorContainerLow': Color(0xFF3B2525),
    'onErrorContainerLow': Color(0xFFFF8A80),
    'buttonPrimaryBackground': Color(0xFF92D4BA),
    'buttonPrimaryForeground': Color(0xFF17231E),
    'buttonSecondaryBackground': Color(0xFF526F61),
    'buttonSecondaryForeground': Color(0xFFE5F5EB),
    'buttonOutlinedForeground': Color(0xFF92D4BA),
    'buttonOutlinedBorder': Color(0xFF92D4BA),
    'buttonDisabledBackground': Color(0xFF30453D),
    'buttonDisabledForeground': Color(0xFF849B90),
  });

  final Map<String, Color> _colors;

  static AppColorPalette of(BuildContext context) =>
      Theme.of(context).extension<AppColorPalette>() ?? light;

  Color _get(String key) => _colors[key]!;

  Color get primary => _get('primary');
  Color get onPrimary => _get('onPrimary');
  Color get primaryContainer => _get('primaryContainer');
  Color get onPrimaryContainer => _get('onPrimaryContainer');
  Color get inversePrimary => _get('inversePrimary');
  Color get secondary => _get('secondary');
  Color get onSecondary => _get('onSecondary');
  Color get secondaryContainer => _get('secondaryContainer');
  Color get onSecondaryContainer => _get('onSecondaryContainer');
  Color get tertiary => _get('tertiary');
  Color get onTertiary => _get('onTertiary');
  Color get tertiaryContainer => _get('tertiaryContainer');
  Color get onTertiaryContainer => _get('onTertiaryContainer');
  Color get error => _get('error');
  Color get onError => _get('onError');
  Color get errorContainer => _get('errorContainer');
  Color get onErrorContainer => _get('onErrorContainer');
  Color get background => _get('background');
  Color get onBackground => _get('onBackground');
  Color get surface => _get('surface');
  Color get surfaceDim => _get('surfaceDim');
  Color get surfaceBright => _get('surfaceBright');
  Color get surfaceContainerLowest => _get('surfaceContainerLowest');
  Color get surfaceContainerLow => _get('surfaceContainerLow');
  Color get surfaceContainer => _get('surfaceContainer');
  Color get surfaceContainerHigh => _get('surfaceContainerHigh');
  Color get surfaceContainerHighest => _get('surfaceContainerHighest');
  Color get surfaceVariant => _get('surfaceVariant');
  Color get surfaceTint => _get('surfaceTint');
  Color get onSurface => _get('onSurface');
  Color get onSurfaceVariant => _get('onSurfaceVariant');
  Color get inverseSurface => _get('inverseSurface');
  Color get inverseOnSurface => _get('inverseOnSurface');
  Color get outline => _get('outline');
  Color get outlineVariant => _get('outlineVariant');
  Color get primaryFixed => _get('primaryFixed');
  Color get primaryFixedDim => _get('primaryFixedDim');
  Color get onPrimaryFixed => _get('onPrimaryFixed');
  Color get onPrimaryFixedVariant => _get('onPrimaryFixedVariant');
  Color get secondaryFixed => _get('secondaryFixed');
  Color get secondaryFixedDim => _get('secondaryFixedDim');
  Color get onSecondaryFixed => _get('onSecondaryFixed');
  Color get onSecondaryFixedVariant => _get('onSecondaryFixedVariant');
  Color get tertiaryFixed => _get('tertiaryFixed');
  Color get tertiaryFixedDim => _get('tertiaryFixedDim');
  Color get onTertiaryFixed => _get('onTertiaryFixed');
  Color get onTertiaryFixedVariant => _get('onTertiaryFixedVariant');
  Color get success => _get('success');
  Color get warning => _get('warning');
  Color get warningContainer => _get('warningContainer');
  Color get onWarning => _get('onWarning');
  Color get errorContainerLow => _get('errorContainerLow');
  Color get onErrorContainerLow => _get('onErrorContainerLow');
  Color get buttonPrimaryBackground => _get('buttonPrimaryBackground');
  Color get buttonPrimaryForeground => _get('buttonPrimaryForeground');
  Color get buttonSecondaryBackground => _get('buttonSecondaryBackground');
  Color get buttonSecondaryForeground => _get('buttonSecondaryForeground');
  Color get buttonOutlinedForeground => _get('buttonOutlinedForeground');
  Color get buttonOutlinedBorder => _get('buttonOutlinedBorder');
  Color get buttonDisabledBackground => _get('buttonDisabledBackground');
  Color get buttonDisabledForeground => _get('buttonDisabledForeground');

  @override
  AppColorPalette copyWith({Map<String, Color>? colors}) => AppColorPalette(colors ?? _colors);

  @override
  AppColorPalette lerp(covariant AppColorPalette? other, double t) {
    if (other == null) return this;
    return AppColorPalette({
      for (final key in _colors.keys) key: Color.lerp(_colors[key], other._colors[key], t)!,
    });
  }
}
