import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/presentation/widgets/budget_auth_guard.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../database/active_meter_controller.dart';
import '../../theme/app_shape_tokens.dart';
import '../../theme/app_typography.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Bottom navigation styled for the app's five primary destinations.
///
/// Destination labels are supplied by the caller so they can be localized.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.backgroundColor,
    this.selectedItemBackgroundColor,
    this.selectedItemForegroundColor,
    this.unselectedItemForegroundColor,
    this.borderColor,
    this.shadowColor,
    this.selectedItemBorderRadius = const BorderRadius.all(
      AppShapeTokens.pill,
    ),
    this.height = 64,
    this.iconSize = 24,
    this.labelStyle,
    this.itemPadding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.small,
      vertical: AppSpacing.micro,
    ),
    this.safeAreaBottom = true,
    super.key,
  }) : assert(destinations.length > 0),
       assert(currentIndex >= 0 && currentIndex < destinations.length),
       assert(height > 0),
       assert(iconSize > 0);

  /// Builds the app's primary bottom navigation bar:
  /// - 5 tabs (`Home`, `Readings`, `Appliances`, `Budget`, `Settings`) for Mechanical meters.
  /// - 4 tabs (`Home`, `Appliances`, `Budget`, `Settings`) for Digital Prepaid meters.
  static Widget primary(
    BuildContext context, {
    required int currentIndex,
    Key? key,
  }) {
    if (!Get.isRegistered<ActiveMeterController>()) {
      Get.put<ActiveMeterController>(ActiveMeterController(), permanent: true);
    }
    final meterCtrl = Get.find<ActiveMeterController>();
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Obx(() {
      final isDigital = meterCtrl.isDigitalPrepaid;
      if (isDigital) {
        final safeIndex = switch (currentIndex) {
          0 || 1 => 0,
          2 => 1,
          3 => 2,
          4 => 3,
          _ => 0,
        };
        return AppBottomNavigationBar(
          key: key,
          currentIndex: safeIndex,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.homeNavHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.kitchen_outlined),
              selectedIcon: const Icon(Icons.kitchen),
              label: l10n.homeNavAppliances,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet),
              label: isArabic ? 'الميزانية' : 'Budget',
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l10n.homeNavSettings,
            ),
          ],
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                context.go('/main-home');
              case 1:
                context.go('/appliances');
              case 2:
                BudgetAuthGuard.navigateToBudget(context);
              case 3:
                context.go('/settings');
            }
          },
        );
      }

      final safeIndex = currentIndex.clamp(0, 4);
      return AppBottomNavigationBar(
        key: key,
        currentIndex: safeIndex,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.homeNavHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.speed_outlined),
            selectedIcon: const Icon(Icons.speed),
            label: l10n.homeNavReadings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.kitchen_outlined),
            selectedIcon: const Icon(Icons.kitchen),
            label: l10n.homeNavAppliances,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: isArabic ? 'الميزانية' : 'Budget',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.homeNavSettings,
          ),
        ],
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/main-home');
            case 1:
              context.go('/reading-history');
            case 2:
              context.go('/appliances');
            case 3:
              BudgetAuthGuard.navigateToBudget(context);
            case 4:
              context.go('/settings');
          }
        },
      );
    });
  }

  /// Destinations to display. Use localized labels from the caller.
  final List<NavigationDestination> destinations;

  /// Index of the currently selected destination.
  final int currentIndex;

  /// Called when a destination is tapped.
  final ValueChanged<int> onDestinationSelected;

  final Color? backgroundColor;
  final Color? selectedItemBackgroundColor;
  final Color? selectedItemForegroundColor;
  final Color? unselectedItemForegroundColor;
  final Color? borderColor;
  final Color? shadowColor;
  final BorderRadius selectedItemBorderRadius;
  final double height;
  final double iconSize;
  final TextStyle? labelStyle;
  final EdgeInsetsGeometry itemPadding;
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor =
        backgroundColor ??
        AppColorPalette.of(context).surfaceContainerLowest.withValues(alpha: 0.95);
    final effectiveBorderColor =
        borderColor ?? AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3);
    final effectiveShadowColor =
        shadowColor ?? AppColorPalette.of(context).onSurface.withValues(alpha: 0.06);
    final effectiveLabelStyle = labelStyle ?? AppTypography.textTheme.labelSmall!;

    final navigation = SizedBox(
      height: height,
      child: Row(
        children: [
          for (var index = 0; index < destinations.length; index++)
            Expanded(
              child: _NavigationItem(
                destination: destinations[index],
                selected: index == currentIndex,
                selectedBackgroundColor:
                    selectedItemBackgroundColor ?? AppColorPalette.of(context).secondaryContainer,
                selectedForegroundColor:
                    selectedItemForegroundColor ?? AppColorPalette.of(context).primary,
                unselectedForegroundColor:
                    unselectedItemForegroundColor ?? AppColorPalette.of(context).onSurfaceVariant,
                borderRadius: selectedItemBorderRadius,
                iconSize: iconSize,
                labelStyle: effectiveLabelStyle,
                padding: itemPadding,
                onTap: () => onDestinationSelected(index),
              ),
            ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        border: Border(top: BorderSide(color: effectiveBorderColor)),
        boxShadow: [
          BoxShadow(
            color: effectiveShadowColor,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: safeAreaBottom ? SafeArea(top: false, child: navigation) : navigation,
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.selectedBackgroundColor,
    required this.selectedForegroundColor,
    required this.unselectedForegroundColor,
    required this.borderRadius,
    required this.iconSize,
    required this.labelStyle,
    required this.padding,
    required this.onTap,
  });

  final NavigationDestination destination;
  final bool selected;
  final Color selectedBackgroundColor;
  final Color selectedForegroundColor;
  final Color unselectedForegroundColor;
  final BorderRadius borderRadius;
  final double iconSize;
  final TextStyle labelStyle;
  final EdgeInsetsGeometry padding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = selected ? selectedForegroundColor : unselectedForegroundColor;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: padding,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: selected ? selectedBackgroundColor : Colors.transparent,
              borderRadius: borderRadius,
            ),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.micro),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme.merge(
                  data: IconThemeData(color: foregroundColor, size: iconSize),
                  child: selected
                      ? (destination.selectedIcon ?? destination.icon)
                      : destination.icon,
                ),
                const SizedBox(height: AppSpacing.micro),
                Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle.copyWith(
                    color: foregroundColor,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
