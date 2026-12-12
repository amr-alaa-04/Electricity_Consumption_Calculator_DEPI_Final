import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_section_title.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsNotificationsSection extends StatelessWidget {
  const SettingsNotificationsSection({
    required this.l10n,
    required this.budgetAlertsEnabled,
    required this.readingReminderEnabled,
    required this.tariffAlertsEnabled,
    required this.onBudgetAlertsChanged,
    required this.onReadingReminderChanged,
    required this.onTariffAlertsChanged,
    this.isDigitalPrepaid = false,
    this.keepLast6MonthsOnly = true,
    this.onKeepLast6MonthsChanged,
    this.onTestNotificationPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final bool budgetAlertsEnabled;
  final bool readingReminderEnabled;
  final bool tariffAlertsEnabled;
  final ValueChanged<bool> onBudgetAlertsChanged;
  final ValueChanged<bool> onReadingReminderChanged;
  final ValueChanged<bool> onTariffAlertsChanged;
  final bool isDigitalPrepaid;
  final bool keepLast6MonthsOnly;
  final ValueChanged<bool>? onKeepLast6MonthsChanged;
  final VoidCallback? onTestNotificationPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SettingsSectionTitle(
        icon: Icons.notifications_active_outlined,
        title: l10n.settingsNotificationsTitle,
      ),
      const SizedBox(height: AppSpacing.small),
      AppSurfaceCard(
        key: const ValueKey('settings-notifications-card'),
        padding: EdgeInsets.zero,
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        borderColor: AppColorPalette.of(context).primary.withValues(alpha: 0.1),
        elevation: 1,
        child: Column(
          children: [
            _NotificationRow(
              alertKey: 'budget',
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.settingsBudgetAlertTitle,
              description: l10n.settingsBudgetAlertDescription,
              value: budgetAlertsEnabled,
              onChanged: onBudgetAlertsChanged,
            ),
            if (!isDigitalPrepaid) ...[
              Divider(
                height: 1,
                color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
              ),
              _NotificationRow(
                alertKey: 'reading-reminder',
                icon: Icons.event_note_outlined,
                title: l10n.settingsReadingReminderTitle,
                description: l10n.settingsReadingReminderDescription,
                value: readingReminderEnabled,
                onChanged: onReadingReminderChanged,
              ),
              if (onTestNotificationPressed != null) ...[
                Divider(
                  height: 1,
                  color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
                ),
                InkWell(
                  key: const ValueKey('settings-test-notification-button'),
                  onTap: onTestNotificationPressed,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.small + 2,
                    ),
                    child: Row(
                      children: [
                        AppIconTile(
                          icon: Icons.notifications_outlined,
                          backgroundColor: AppColorPalette.of(context).surfaceContainer,
                        ),
                        const SizedBox(width: AppSpacing.small + 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Localizations.localeOf(context).languageCode == 'ar'
                                    ? 'إرسال إشعار تجريبي'
                                    : 'Send Test Notification',
                                style: AppTypography.textTheme.bodyMedium?.copyWith(
                                  color: AppColorPalette.of(context).primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                Localizations.localeOf(context).languageCode == 'ar'
                                    ? 'تحقق من وصول تنبيه القراءة اليومية (8:00 صباحاً) فوراً'
                                    : 'Verify daily 8:00 AM reading reminder delivery right now',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.textTheme.bodySmall?.copyWith(
                                  color: AppColorPalette.of(context).onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Icon(
                          Icons.send_rounded,
                          size: 18,
                          color: AppColorPalette.of(context).primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
            Divider(
              height: 1,
              color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
            ),
            _NotificationRow(
              alertKey: 'tariff',
              icon: Icons.tips_and_updates_outlined,
              title: l10n.settingsTariffAlertsTitle,
              description: l10n.settingsTariffAlertsDescription,
              value: tariffAlertsEnabled,
              onChanged: onTariffAlertsChanged,
            ),
            if (!isDigitalPrepaid && onKeepLast6MonthsChanged != null) ...[
              Divider(
                height: 1,
                color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
              ),
              _NotificationRow(
                alertKey: 'retention',
                icon: Icons.auto_delete_outlined,
                title: Localizations.localeOf(context).languageCode == 'ar'
                    ? 'الاحتفاظ بقراءات آخر 6 أشهر فقط'
                    : 'Keep only last 6 months of readings',
                description: Localizations.localeOf(context).languageCode == 'ar'
                    ? 'حذف القراءات الأقدم من 180 يوماً تلقائياً لتوفير المساحة'
                    : 'Automatically delete readings older than 180 days',
                value: keepLast6MonthsOnly,
                onChanged: onKeepLast6MonthsChanged!,
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.alertKey,
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String alertKey;
  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.medium,
      vertical: AppSpacing.small + 2,
    ),
    child: Row(
      children: [
        AppIconTile(icon: icon, backgroundColor: AppColorPalette.of(context).surfaceContainer),
        const SizedBox(width: AppSpacing.small + 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Switch.adaptive(
          key: ValueKey('settings-alert-$alertKey'),
          value: value,
          onChanged: onChanged,
          activeTrackColor: Theme.of(context).brightness == Brightness.dark
              ? AppColorPalette.of(context).primary
              : AppColorPalette.of(context).primaryContainer,
          activeThumbColor: Theme.of(context).brightness == Brightness.dark
              ? AppColorPalette.of(context).onPrimary
              : null,
        ),
      ],
    ),
  );
}
