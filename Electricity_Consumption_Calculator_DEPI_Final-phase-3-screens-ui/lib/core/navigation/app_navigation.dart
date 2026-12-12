import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Navigation helpers for secondary screens that can also be opened directly.
abstract final class AppNavigation {
  /// Returns to the actual route beneath the current one when possible.
  ///
  /// [fallbackLocation] is only used when the current route has no previous
  /// route in the GoRouter stack, such as when it was opened directly.
  static void popOrGo(BuildContext context, String fallbackLocation) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(fallbackLocation);
    }
  }
}
