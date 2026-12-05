import 'package:flutter/material.dart';

import 'app_text_field.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Search input with a standard leading search affordance.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? labelText;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      enabled: enabled,
      prefixIcon: Icon(Icons.search, color: AppColorPalette.of(context).onSurfaceVariant),
    );
  }
}
