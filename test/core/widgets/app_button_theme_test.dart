import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:electricity_consumption_calculator/core/theme/app_theme.dart';
import 'package:electricity_consumption_calculator/core/widgets/buttons/app_button.dart';

void main() {
  const primaryBackground = Color(0xFF92D4BA);
  const primaryForeground = Color(0xFF17231E);
  const secondaryBackground = Color(0xFF526F61);
  const secondaryForeground = Color(0xFFE5F5EB);
  const disabledBackground = Color(0xFF30453D);
  const disabledForeground = Color(0xFF849B90);

  test('dark palette exposes the approved button roles', () {
    final palette = AppColorPalette.dark;

    expect(palette.buttonPrimaryBackground, primaryBackground);
    expect(palette.buttonPrimaryForeground, primaryForeground);
    expect(palette.buttonSecondaryBackground, secondaryBackground);
    expect(palette.buttonSecondaryForeground, secondaryForeground);
    expect(palette.buttonOutlinedForeground, primaryBackground);
    expect(palette.buttonOutlinedBorder, primaryBackground);
    expect(palette.buttonDisabledBackground, disabledBackground);
    expect(palette.buttonDisabledForeground, disabledForeground);
  });

  testWidgets('AppButton variants apply semantic dark colors to custom styles', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Column(
            children: [
              AppButton(
                key: const ValueKey('primary'),
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                ),
                child: const Text('Primary'),
              ),
              AppButton(
                key: const ValueKey('secondary'),
                variant: AppButtonVariant.secondary,
                onPressed: () {},
                child: const Text('Secondary'),
              ),
              AppButton(
                key: const ValueKey('outlined'),
                variant: AppButtonVariant.outlined,
                onPressed: () {},
                child: const Text('Outlined'),
              ),
              AppButton(
                key: const ValueKey('overlay-outlined'),
                variant: AppButtonVariant.outlined,
                onPressed: () {},
                preserveCustomBackground: true,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xCC26332D),
                ),
                child: const Text('Overlay'),
              ),
              AppButton(
                key: const ValueKey('disabled'),
                onPressed: null,
                child: const Text('Disabled'),
              ),
            ],
          ),
        ),
      ),
    );

    final primary = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const ValueKey('primary')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(primary.style?.backgroundColor?.resolve({}), primaryBackground);
    expect(primary.style?.foregroundColor?.resolve({}), primaryForeground);
    expect(primary.style?.minimumSize?.resolve({}), const Size(0, 48));

    final secondary = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const ValueKey('secondary')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(secondary.style?.backgroundColor?.resolve({}), secondaryBackground);
    expect(secondary.style?.foregroundColor?.resolve({}), secondaryForeground);

    final outlined = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const ValueKey('outlined')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(outlined.style?.backgroundColor?.resolve({}), Colors.transparent);
    expect(outlined.style?.foregroundColor?.resolve({}), primaryBackground);
    expect(
      outlined.style?.side?.resolve({})?.color,
      primaryBackground,
    );

    final overlayOutlined = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const ValueKey('overlay-outlined')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(
      overlayOutlined.style?.backgroundColor?.resolve({}),
      const Color(0xCC26332D),
    );

    final disabled = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const ValueKey('disabled')),
        matching: find.byType(FilledButton),
      ),
    );
    const disabledState = {WidgetState.disabled};
    expect(
      disabled.style?.backgroundColor?.resolve(disabledState),
      disabledBackground,
    );
    expect(
      disabled.style?.foregroundColor?.resolve(disabledState),
      disabledForeground,
    );
  });

  test('dark Material button themes use the same palette roles', () {
    final palette = AppColorPalette.dark;
    final filledStyle = AppTheme.dark.filledButtonTheme.style!;
    final outlinedStyle = AppTheme.dark.outlinedButtonTheme.style!;
    final textStyle = AppTheme.dark.textButtonTheme.style!;

    expect(
      filledStyle.backgroundColor?.resolve({}),
      palette.buttonPrimaryBackground,
    );
    expect(
      filledStyle.foregroundColor?.resolve({}),
      palette.buttonPrimaryForeground,
    );
    expect(
      filledStyle.backgroundColor?.resolve({WidgetState.disabled}),
      palette.buttonDisabledBackground,
    );
    expect(
      filledStyle.foregroundColor?.resolve({WidgetState.disabled}),
      palette.buttonDisabledForeground,
    );
    expect(
      outlinedStyle.foregroundColor?.resolve({}),
      palette.buttonOutlinedForeground,
    );
    expect(textStyle.foregroundColor?.resolve({}), palette.buttonOutlinedForeground);
    expect(
      textStyle.foregroundColor?.resolve({WidgetState.disabled}),
      palette.buttonDisabledForeground,
    );
  });

  testWidgets('light primary button keeps its existing colors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppButton(
            key: const ValueKey('light-primary'),
            onPressed: () {},
            child: const Text('Primary'),
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(
      button.style?.backgroundColor?.resolve({}),
      AppColorPalette.light.primaryContainer,
    );
    expect(
      button.style?.foregroundColor?.resolve({}),
      AppColorPalette.light.onPrimary,
    );
  });
}
