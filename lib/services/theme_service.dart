import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends GetxService {
  static const _kKey = 'theme_mode'; // stored as 'system'|'light'|'dark'

  // Rx version so UI can observe changes if needed
  final Rx<ThemeMode> themeModeRx = ThemeMode.system.obs;

  ThemeMode get themeMode => themeModeRx.value;

  // initialize from SharedPreferences
  Future<ThemeService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kKey) ?? 'system';
    themeModeRx.value = _fromString(s);
    // inform Get about initial theme
    Get.changeThemeMode(themeModeRx.value);
    return this;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    themeModeRx.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kKey, _toString(mode));
    // apply immediately
    Get.changeThemeMode(mode);
  }

  String _toString(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _fromString(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
