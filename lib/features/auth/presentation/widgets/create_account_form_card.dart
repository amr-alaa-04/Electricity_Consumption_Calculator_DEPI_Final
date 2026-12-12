import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/inputs/app_password_field.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class CreateAccountFormCard extends StatelessWidget {
  const CreateAccountFormCard({
    required this.l10n,
    this.fullNameController,
    this.emailController,
    this.phoneController,
    this.passwordController,
    this.confirmPasswordController,
    this.errorText,
    this.isLoading = false,
    this.onSubmitPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final TextEditingController? fullNameController;
  final TextEditingController? emailController;
  final TextEditingController? phoneController;
  final TextEditingController? passwordController;
  final TextEditingController? confirmPasswordController;
  final String? errorText;
  final bool isLoading;
  final VoidCallback? onSubmitPressed;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: const EdgeInsets.all(AppSpacing.large),
    borderRadius: const BorderRadius.all(AppShapeTokens.large),
    elevation: 2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          key: const ValueKey('create-account-title'),
          l10n.createAccountTitle,
          style: AppTypography.textTheme.headlineMedium?.copyWith(
            color: AppColorPalette.of(context).primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        _fieldLabel(context, l10n.createAccountFullNameLabel),
        AppTextField(
          key: const ValueKey('create-account-full-name'),
          controller: fullNameController,
          hintText: l10n.createAccountFullNameHint,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: [AutofillHints.name],
          enabled: !isLoading,
          prefixIcon: Icon(Icons.person_outline),
        ),
        const SizedBox(height: AppSpacing.medium),
        _fieldLabel(context, l10n.createAccountEmailLabel),
        AppTextField(
          key: const ValueKey('create-account-email'),
          controller: emailController,
          hintText: l10n.createAccountEmailHint,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          textDirection: TextDirection.ltr,
          autofillHints: [AutofillHints.email],
          autocorrect: false,
          enabled: !isLoading,
          prefixIcon: Icon(Icons.mail_outline),
        ),
        const SizedBox(height: AppSpacing.medium),
        _fieldLabel(context, l10n.createAccountPhoneLabel),
        AppTextField(
          key: const ValueKey('create-account-phone'),
          controller: phoneController,
          hintText: l10n.createAccountPhoneHint,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          textDirection: TextDirection.ltr,
          autofillHints: [AutofillHints.telephoneNumber],
          enabled: !isLoading,
          prefixIcon: Icon(Icons.phone_outlined),
        ),
        const SizedBox(height: AppSpacing.medium),
        _fieldLabel(context, l10n.welcomePasswordLabel),
        AppPasswordField(
          key: const ValueKey('create-account-password'),
          controller: passwordController,
          hintText: l10n.createAccountPasswordHint,
          enabled: !isLoading,
        ),
        const SizedBox(height: AppSpacing.medium),
        _fieldLabel(context, l10n.createAccountConfirmPasswordLabel),
        AppPasswordField(
          key: const ValueKey('create-account-confirm-password'),
          controller: confirmPasswordController,
          hintText: l10n.createAccountConfirmPasswordHint,
          enabled: !isLoading,
        ),
        if (errorText != null && errorText!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.small),
          Text(
            errorText!,
            key: const ValueKey('create-account-error-text'),
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColorPalette.of(context).error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.large),
        AppButton(
          key: const ValueKey('create-account-submit'),
          expand: true,
          onPressed: isLoading ? null : onSubmitPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 52),
            backgroundColor: AppColorPalette.of(context).primaryContainer,
            foregroundColor: AppColorPalette.of(context).onPrimary,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(AppShapeTokens.large),
            ),
            textStyle: AppTypography.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(l10n.createAccountButton),
        ),
      ],
    ),
  );

  Widget _fieldLabel(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.micro),
    child: Text(
      text,
      style: AppTypography.textTheme.labelMedium?.copyWith(
        color: AppColorPalette.of(context).onSurface,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
