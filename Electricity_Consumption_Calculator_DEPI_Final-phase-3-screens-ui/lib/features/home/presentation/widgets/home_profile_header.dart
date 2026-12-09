import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeProfileHeader extends StatelessWidget {
  const HomeProfileHeader({required this.l10n, super.key});

  final AppLocalizations l10n;

  String _resolveDisplayName(User? user) {
    final fullName = user?.userMetadata?['full_name']?.toString().trim();
    if (fullName != null && fullName.isNotEmpty) {
      return fullName;
    }

    final email = user?.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }

    return l10n.homeGreeting;
  }

  String _resolveInitials(String name, User? user) {
    if (user == null) {
      return l10n.homeAvatarInitials;
    }

    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    if (parts.isNotEmpty && parts.first.isNotEmpty) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word[0].toUpperCase();
    }

    return l10n.homeAvatarInitials;
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final displayName = _resolveDisplayName(user);
    final initials = _resolveInitials(displayName, user);
    final greetingText = user != null ? 'Hello, $displayName' : l10n.homeGreeting;

    return LayoutBuilder(
      builder: (context, constraints) {
        final identity = Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColorPalette.of(context).surfaceContainer,
                border: Border.all(
                  color: AppColorPalette.of(context).secondary.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: AppTypography.textTheme.labelLarge?.copyWith(
                    color: AppColorPalette.of(context).primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          greetingText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.textTheme.headlineSmall?.copyWith(
                            color: AppColorPalette.of(context).onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.micro),
                      Icon(Icons.verified, color: AppColorPalette.of(context).secondary, size: 16),
                    ],
                  ),
                  Text(
                    l10n.homeGreetingDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColorPalette.of(context).onSurfaceVariant
                          : AppColorPalette.of(context).outline,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        final meterBadge = DecoratedBox(
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainer,
            border: Border.all(
              color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
            ),
            borderRadius: const BorderRadius.all(AppShapeTokens.pill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.small + AppSpacing.micro,
              vertical: AppSpacing.micro,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.speed, color: AppColorPalette.of(context).secondary, size: 16),
                const SizedBox(width: AppSpacing.micro),
                Text(
                  l10n.homeSmartMeter,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).secondary,
                  ),
                ),
              ],
            ),
          ),
        );

        if (constraints.maxWidth < 380) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              identity,
              const SizedBox(height: AppSpacing.small),
              Align(alignment: AlignmentDirectional.centerEnd, child: meterBadge),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: identity),
            meterBadge,
          ],
        );
      },
    );
  }
}