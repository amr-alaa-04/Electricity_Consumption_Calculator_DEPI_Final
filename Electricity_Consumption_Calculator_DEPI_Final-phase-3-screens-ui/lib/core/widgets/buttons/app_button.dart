import 'package:flutter/material.dart';

import '../../theme/app_shape_tokens.dart';
import '../../theme/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

enum AppButtonVariant { primary, secondary, outlined, text }

/// Shared action button with design-system variants and common async states.
///
/// For asynchronous actions, callers should set [isLoading] to true before the
/// first `await`. While loading, this widget sets its button callback to null.
/// It intentionally does not own asynchronous state or lock callbacks itself.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.child,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = false,
    this.preserveCustomBackground = false,
    this.style,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool expand;

  /// Keeps an intentional background treatment, such as a camera overlay.
  final bool preserveCustomBackground;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final baseStyle = style ?? _styleFor(context, variant);
    final effectiveStyle = Theme.of(context).brightness == Brightness.dark
        ? _applyDarkButtonColors(
            baseStyle,
            variant,
            palette,
            preserveCustomBackground: preserveCustomBackground,
          )
        : baseStyle;
    final buttonChild = isLoading
        ? Semantics(
            liveRegion: true,
            label: AppLocalizations.of(context)!.loading,
            child: SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: switch (variant) {
                  AppButtonVariant.primary => palette.buttonPrimaryForeground,
                  AppButtonVariant.secondary => palette.buttonSecondaryForeground,
                  AppButtonVariant.outlined ||
                  AppButtonVariant.text => palette.buttonOutlinedForeground,
                },
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                leadingIcon!,
                const SizedBox(width: AppSpacing.small),
              ],
              child,
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.small),
                trailingIcon!,
              ],
            ],
          );

    final enabledCallback = isLoading ? null : onPressed;
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: enabledCallback,
        style: effectiveStyle,
        child: buttonChild,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: enabledCallback,
        style: effectiveStyle,
        child: buttonChild,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: enabledCallback,
        style: effectiveStyle,
        child: buttonChild,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: enabledCallback,
        style: effectiveStyle,
        child: buttonChild,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  ButtonStyle _applyDarkButtonColors(
    ButtonStyle style,
    AppButtonVariant variant,
    AppColorPalette palette, {
    required bool preserveCustomBackground,
  }) {
    final enabledBackground = switch (variant) {
      AppButtonVariant.primary => palette.buttonPrimaryBackground,
      AppButtonVariant.secondary => palette.buttonSecondaryBackground,
      AppButtonVariant.outlined || AppButtonVariant.text => Colors.transparent,
    };
    final enabledForeground = switch (variant) {
      AppButtonVariant.primary => palette.buttonPrimaryForeground,
      AppButtonVariant.secondary => palette.buttonSecondaryForeground,
      AppButtonVariant.outlined || AppButtonVariant.text => palette.buttonOutlinedForeground,
    };

    return style.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => variant == AppButtonVariant.text
            ? Colors.transparent
            : states.contains(WidgetState.disabled)
            ? palette.buttonDisabledBackground
            : preserveCustomBackground
            ? style.backgroundColor?.resolve(states) ?? enabledBackground
            : enabledBackground,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? palette.buttonDisabledForeground
            : enabledForeground,
      ),
      side: switch (variant) {
        AppButtonVariant.outlined => WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.disabled)
                ? palette.buttonDisabledForeground
                : palette.buttonOutlinedBorder,
          ),
        ),
        AppButtonVariant.secondary => const WidgetStatePropertyAll(BorderSide.none),
        AppButtonVariant.primary || AppButtonVariant.text => style.side,
      },
    );
  }

  ButtonStyle _styleFor(BuildContext context, AppButtonVariant variant) {
    final textStyle = AppTypography.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: AppShapeTokens.standardBorderRadius,
    );

    return switch (variant) {
      AppButtonVariant.primary => FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: AppColorPalette.of(context).primaryContainer,
        foregroundColor: AppColorPalette.of(context).onPrimary,
        disabledBackgroundColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.38),
        elevation: 4,
        shadowColor: AppColorPalette.of(context).primary.withValues(alpha: 0.2),
        overlayColor: AppColorPalette.of(context).primary.withValues(alpha: 0.08),
        shape: shape,
        textStyle: textStyle,
      ),
      AppButtonVariant.secondary => OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: AppColorPalette.of(context).secondaryContainer.withValues(alpha: 0.6),
        foregroundColor: AppColorPalette.of(context).primaryContainer,
        disabledBackgroundColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.38),
        side: BorderSide(color: AppColorPalette.of(context).secondary.withValues(alpha: 0.3)),
        shape: shape,
        textStyle: textStyle,
      ),
      AppButtonVariant.outlined => OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        foregroundColor: AppColorPalette.of(context).primaryContainer,
        disabledForegroundColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.38),
        side: BorderSide(color: AppColorPalette.of(context).secondary),
        shape: shape,
        textStyle: textStyle,
      ),
      AppButtonVariant.text => TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: AppColorPalette.of(context).primaryContainer,
        disabledForegroundColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.38),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppShapeTokens.pill),
        ),
        textStyle: textStyle,
      ),
    };
  }
}
