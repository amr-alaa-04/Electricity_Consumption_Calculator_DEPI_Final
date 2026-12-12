import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../theme/app_color_palette.dart';
import '../theme/app_shape_tokens.dart';
import '../theme/app_typography.dart';
import 'notification_service.dart';

/// Bottom sheet opened from the Home notification bell icon showing scheduled
/// 8:00 AM reminders and recent triggered alerts.
class NotificationCenterSheet extends StatelessWidget {
  const NotificationCenterSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: AppShapeTokens.extraLarge),
    ),
    builder: (_) => const NotificationCenterSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final next8Am = DateTime.now().add(
      NotificationService.calculateDelayUntilNext8Am(),
    );
    final nextRunLabel = DateFormat.jm(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(next8Am);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.58,
      minChildSize: 0.35,
      maxChildSize: 0.85,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.large,
          AppSpacing.medium,
          AppSpacing.large,
          AppSpacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.outlineVariant.withValues(alpha: 0.5),
                  borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Row(
              children: [
                Icon(Icons.notifications_active_outlined, color: palette.primary),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Text(
                    isArabic ? 'مركز الإشعارات' : 'Notification Center',
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: NotificationService.clearHistory,
                  child: Text(isArabic ? 'مسح' : 'Clear'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Container(
              padding: const EdgeInsets.all(AppSpacing.medium),
              decoration: BoxDecoration(
                color: palette.surfaceContainer,
                borderRadius: const BorderRadius.all(AppShapeTokens.large),
              ),
              child: Row(
                children: [
                  Icon(
                    NotificationService.readingReminderActive
                        ? Icons.alarm_on_rounded
                        : Icons.alarm_off_rounded,
                    color: NotificationService.readingReminderActive
                        ? palette.secondary
                        : palette.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic
                              ? 'تذكير القراءة اليومي (8:00 صباحاً)'
                              : 'Daily Reading Reminder (8:00 AM)',
                          style: AppTypography.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: palette.onSurface,
                          ),
                        ),
                        Text(
                          NotificationService.readingReminderActive
                              ? (isArabic
                                  ? 'مُفعّل • التنبيه القادم الساعة $nextRunLabel'
                                  : 'Active • Next reminder at $nextRunLabel')
                              : (isArabic
                                  ? 'متوقف • يمكنك تفعيله من الإعدادات'
                                  : 'Paused • Enable in Settings'),
                          style: AppTypography.textTheme.bodySmall?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Expanded(
              child: ValueListenableBuilder<List<NotificationCenterItem>>(
                valueListenable: NotificationService.alertsHistory,
                builder: (context, items, _) {
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 44,
                            color: palette.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.small),
                          Text(
                            isArabic
                                ? 'لا توجد تنبيهات حديثة حتى الآن'
                                : 'No recent alerts yet',
                            style: AppTypography.textTheme.bodyMedium?.copyWith(
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.medium),
                          OutlinedButton.icon(
                            onPressed: () =>
                                NotificationService.showTestNotification(
                              isArabic: isArabic,
                            ),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: Text(
                              isArabic
                                  ? 'إرسال إشعار تجريبي'
                                  : 'Send Test Notification',
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    controller: scrollController,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final timeStr = DateFormat.jm(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(item.timestamp);
                      final icon = switch (item.channelKey) {
                        NotificationService.budgetAlertChannelKey =>
                          Icons.account_balance_wallet_outlined,
                        NotificationService.tariffAlertChannelKey =>
                          Icons.trending_up_rounded,
                        _ => Icons.bolt_rounded,
                      };
                      return ListTile(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(AppShapeTokens.large),
                        ),
                        tileColor: palette.surfaceContainerLowest,
                        leading: CircleAvatar(
                          backgroundColor: palette.surfaceContainerHigh,
                          child: Icon(icon, color: palette.primary, size: 20),
                        ),
                        title: Text(
                          item.title,
                          style: AppTypography.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${item.body}\n$timeStr',
                          style: AppTypography.textTheme.bodySmall?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                        isThreeLine: true,
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.route);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
