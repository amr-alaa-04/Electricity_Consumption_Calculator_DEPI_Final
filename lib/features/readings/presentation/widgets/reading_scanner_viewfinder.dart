import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../controllers/reading_scanner_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingScannerViewfinder extends StatefulWidget {
  const ReadingScannerViewfinder({
    required this.l10n,
    required this.readingDigits,
    required this.readingFraction,
    required this.accuracyPercent,
    required this.ocrVersion,
    required this.onFlashPressed,
    required this.onRetakePressed,
    this.onGalleryPressed,
    this.isProcessing = false,
    super.key,
  });

  final AppLocalizations l10n;
  final String readingDigits;
  final String readingFraction;
  final int accuracyPercent;
  final String ocrVersion;
  final VoidCallback onFlashPressed;
  final VoidCallback onRetakePressed;
  final VoidCallback? onGalleryPressed;
  final bool isProcessing;

  @override
  State<ReadingScannerViewfinder> createState() => _ReadingScannerViewfinderState();
}

class _ReadingScannerViewfinderState extends State<ReadingScannerViewfinder> {
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<ReadingScannerController>()) {
      ReadingScannerBinding().dependencies();
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController && Get.isRegistered<ReadingScannerController>()) {
      Get.delete<ReadingScannerController>();
    }
    super.dispose();
  }

  AppLocalizations get l10n => widget.l10n;
  String get readingDigits => widget.readingDigits;
  String get readingFraction => widget.readingFraction;
  int get accuracyPercent => widget.accuracyPercent;
  String get ocrVersion => widget.ocrVersion;
  VoidCallback get onFlashPressed => widget.onFlashPressed;
  VoidCallback get onRetakePressed => widget.onRetakePressed;
  VoidCallback? get onGalleryPressed => widget.onGalleryPressed;
  bool get isProcessing => widget.isProcessing;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ReadingScannerController>()) {
      ReadingScannerBinding().dependencies();
      _ownsController = true;
    }
    final controller = Get.find<ReadingScannerController>();
    final palette = AppColorPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSurfaceCard(
      padding: EdgeInsets.zero,
      backgroundColor: isDark ? palette.background : palette.inverseSurface,
      borderColor: palette.primary.withValues(alpha: 0.2),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      elevation: 2,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: SizedBox(height: 224, child: _viewfinder(controller)),
            ),
            Container(
              color: palette.primaryContainer.withValues(alpha: 0.9),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.small + AppSpacing.micro,
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: palette.secondaryFixed,
                      shape: BoxShape.circle,
                    ),
                    child: isProcessing
                        ? Padding(
                            padding: const EdgeInsets.all(4),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isDark ? palette.onSecondaryFixed : palette.primary,
                            ),
                          )
                        : Icon(
                            Icons.check,
                            size: 16,
                            color: isDark ? palette.onSecondaryFixed : palette.primary,
                          ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Text(
                      l10n.readingsOcrSuccess(accuracyPercent),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.textTheme.labelMedium?.copyWith(
                        color: isDark ? palette.onPrimaryContainer : palette.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Text(
                    l10n.readingsOcrVersion(ocrVersion),
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: palette.secondaryFixed,
                      fontFamily: AppTypography.latinFontFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewfinder(ReadingScannerController controller) => LayoutBuilder(
    builder: (context, constraints) {
      final palette = AppColorPalette.of(context);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final roiRect = controller.computeRoiRect(
        Size(constraints.maxWidth, constraints.maxHeight),
      );

      return Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [palette.surface, palette.background, palette.surfaceContainerHigh]
                    : [palette.tertiary, palette.inverseSurface, palette.primary],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: controller.bracketOpacity,
            builder: (context, child) => CustomPaint(
              painter: _MeterRoiOverlayPainter(
                roiRect: roiRect,
                borderColor: palette.secondaryFixed,
                opacity: controller.bracketOpacity.value,
                numDrums: 6,
              ),
            ),
          ),
          AnimatedBuilder(
            animation: controller.scanPosition,
            builder: (context, child) => Positioned(
              top: roiRect.top + 4 + (roiRect.height - 8) * controller.scanPosition.value,
              left: roiRect.left + 8,
              right: constraints.maxWidth - roiRect.right + 8,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppColorPalette.of(context).secondaryFixed,
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColorPalette.of(context).secondaryFixed.withValues(alpha: 0.65),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.small,
            left: AppSpacing.medium,
            right: AppSpacing.medium,
            child: Center(child: _detectedReading(context, controller)),
          ),
          Positioned(
            bottom: AppSpacing.small + AppSpacing.micro,
            left: AppSpacing.small,
            right: AppSpacing.small,
            child: Row(
              children: [
                Expanded(child: _retakeButton(context, controller)),
                if (onGalleryPressed != null) ...[
                  const SizedBox(width: AppSpacing.micro),
                  Expanded(child: _galleryButton(context)),
                ],
                const SizedBox(width: AppSpacing.micro),
                Expanded(child: _flashButton(context, controller)),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _detectedReading(BuildContext context, ReadingScannerController controller) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.94)
          : AppColorPalette.of(context).inverseSurface.withValues(alpha: 0.88),
      border: Border.all(color: AppColorPalette.of(context).secondary.withValues(alpha: 0.4)),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      boxShadow: [
        BoxShadow(
          color: AppColorPalette.of(context).onSurface.withValues(alpha: 0.3),
          blurRadius: 12,
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium + AppSpacing.small,
        vertical: AppSpacing.small + AppSpacing.micro,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).secondaryFixed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.micro),
              Flexible(
                child: Text(
                  l10n.readingsDetectedMeterScreen,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).secondaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.micro),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < readingDigits.length; index++) ...[
                    if (index > 0) const SizedBox(width: AppSpacing.micro),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: index < 2
                            ? AppColorPalette.of(context).primary.withValues(alpha: 0.5)
                            : AppColorPalette.of(context).primaryContainer,
                        border: Border.all(
                          color: index < 2
                              ? AppColorPalette.of(context).secondary.withValues(alpha: 0.2)
                              : AppColorPalette.of(context).secondaryFixed,
                        ),
                        borderRadius: const BorderRadius.all(AppShapeTokens.standard),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.small - AppSpacing.micro,
                          vertical: AppSpacing.micro,
                        ),
                        child: Text(
                          readingDigits[index],
                          style: AppTypography.textTheme.headlineLarge?.copyWith(
                            color: AppColorPalette.of(context).secondaryFixed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.micro),
                  Text(
                    readingFraction,
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColorPalette.of(context).secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _flashButton(BuildContext context, ReadingScannerController controller) => AppButton(
    variant: AppButtonVariant.outlined,
    onPressed: onFlashPressed,
    leadingIcon: const Icon(Icons.flash_on, size: 15),
    preserveCustomBackground: true,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
      foregroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).onSurface
          : AppColorPalette.of(context).surfaceVariant,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.9)
          : AppColorPalette.of(context).inverseSurface.withValues(alpha: 0.8),
      side: BorderSide(color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3)),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(AppShapeTokens.pill),
      ),
      textStyle: AppTypography.textTheme.labelSmall,
    ),
    child: Flexible(
      child: Text(
        l10n.readingsFlash,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );

  Widget _retakeButton(BuildContext context, ReadingScannerController controller) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AppButton(
      onPressed: isProcessing ? null : onRetakePressed,
      leadingIcon: const Icon(Icons.photo_camera_outlined, size: 15),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
        backgroundColor: AppColorPalette.of(context).secondary,
        foregroundColor: AppColorPalette.of(context).onSecondary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppShapeTokens.pill),
        ),
        textStyle: AppTypography.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Flexible(
        child: Text(
          isArabic ? 'مسح' : 'Scan',
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _galleryButton(BuildContext context) => AppButton(
    variant: AppButtonVariant.outlined,
    onPressed: isProcessing ? null : onGalleryPressed,
    leadingIcon: const Icon(Icons.photo_library_outlined, size: 15),
    preserveCustomBackground: true,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
      foregroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).onSurface
          : AppColorPalette.of(context).surfaceVariant,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.9)
          : AppColorPalette.of(context).inverseSurface.withValues(alpha: 0.8),
      side: BorderSide(color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3)),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(AppShapeTokens.pill),
      ),
      textStyle: AppTypography.textTheme.labelSmall,
    ),
    child: Flexible(
      child: Text(
        Localizations.localeOf(context).languageCode == 'ar' ? 'المعرض' : 'Gallery',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );

}

/// Renders a darkened scrim outside the 4.5:1 meter ROI box, corner brackets,
/// and 6 vertical mechanical drum slot guides.
class _MeterRoiOverlayPainter extends CustomPainter {
  const _MeterRoiOverlayPainter({
    required this.roiRect,
    required this.borderColor,
    required this.opacity,
    this.numDrums = 6,
  });

  final Rect roiRect;
  final Color borderColor;
  final double opacity;
  final int numDrums;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(roiRect, const Radius.circular(8)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(backgroundPath, backgroundPaint);

    final borderPaint = Paint()
      ..color = borderColor.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(roiRect, const Radius.circular(8)),
      borderPaint,
    );

    final cornerPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final cornerLen = roiRect.height * 0.28;
    canvas.drawLine(Offset(roiRect.left, roiRect.top + cornerLen), Offset(roiRect.left, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.top), Offset(roiRect.left + cornerLen, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.right - cornerLen, roiRect.top), Offset(roiRect.right, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.right, roiRect.top), Offset(roiRect.right, roiRect.top + cornerLen), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.bottom - cornerLen), Offset(roiRect.left, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.bottom), Offset(roiRect.left + cornerLen, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.right - cornerLen, roiRect.bottom), Offset(roiRect.right, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.right, roiRect.bottom), Offset(roiRect.right, roiRect.bottom - cornerLen), cornerPaint);

    final drumWidth = roiRect.width / numDrums;
    final tickLen = roiRect.height * 0.20;
    final slotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 1; i < numDrums; i++) {
      final x = roiRect.left + i * drumWidth;
      canvas.drawLine(Offset(x, roiRect.top), Offset(x, roiRect.top + tickLen), slotPaint);
      canvas.drawLine(Offset(x, roiRect.bottom - tickLen), Offset(x, roiRect.bottom), slotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MeterRoiOverlayPainter oldDelegate) =>
      oldDelegate.roiRect != roiRect ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.opacity != opacity ||
      oldDelegate.numDrums != numDrums;
}
