import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSnack {
  static void error(String title, String message) {
    final theme = Theme.of(Get.context!);
    _show(
      title: title,
      message: message,
      background: theme.colorScheme.surface,
      accent: theme.colorScheme.error,
      titleColor: theme.colorScheme.onSurface,
      messageColor: theme.colorScheme.onSurfaceVariant,
    );
  }

  static void success(String title, String message) {
    final theme = Theme.of(Get.context!);
    _show(
      title: title,
      message: message,
      background: theme.colorScheme.surface,
      accent: theme.colorScheme.primary,
      titleColor: theme.colorScheme.onSurface,
      messageColor: theme.colorScheme.onSurfaceVariant,
    );
  }

  static void info(String title, String message) {
    final theme = Theme.of(Get.context!);
    _show(
      title: title,
      message: message,
      background: theme.colorScheme.surface,
      accent: theme.colorScheme.secondary,
      titleColor: theme.colorScheme.onSurface,
      messageColor: theme.colorScheme.onSurfaceVariant,
    );
  }

  static void _show({
    required String title,
    required String message,
    required Color background,
    required Color accent,
    required Color titleColor,
    required Color messageColor,
  }) {
    Get.snackbar(
      "",
      "",
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      backgroundColor: background,
      leftBarIndicatorColor: accent,
      borderColor: accent.withValues(alpha: 0.25),
      borderWidth: 1,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
      titleText: Text(
        title,
        style: Theme.of(Get.context!).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
      ),
      messageText: Text(
        message,
        style: Theme.of(Get.context!).textTheme.bodyMedium?.copyWith(
              color: messageColor,
            ),
      ),
    );
  }
}
