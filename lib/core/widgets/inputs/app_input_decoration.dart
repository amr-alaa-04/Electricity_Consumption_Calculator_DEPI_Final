import 'package:flutter/material.dart';

import '../../theme/app_shape_tokens.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Shared field decoration so wrappers keep identical dimensions and states.
abstract final class AppInputDecoration {
  static InputDecoration build(
    BuildContext context, {
    String? labelText,
    String? hintText,
    String? helperText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final palette = AppColorPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.all(AppShapeTokens.medium);

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColorPalette.of(context).surfaceContainerLowest,
      isDense: false,
      constraints: const BoxConstraints(minHeight: 52),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.small,
      ),
      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: isDark ? palette.onSurfaceVariant : palette.outlineVariant,
      ),
      border: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: isDark ? palette.primary : palette.secondary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
    );
  }
}
