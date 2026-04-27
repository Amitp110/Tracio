@Deprecated(
  'Do not use this file directly. Use import package:lighthouse_infra/resource/resource.dart; instead.',
)
library;

import 'package:flutter/material.dart';

class AppColors {
  // Base
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  /// Styles
  static const Color background = Color(0xFFEDF2F7);
  static const Color text = Color(0xFF2C3E50);
  static const Color grey = Color(0xFF5B6E85);
  static const Color sub = Color(0xFF6B7F99);
  static Color hint = Color(0xFFA8BAD0);
  static const Color border = Color(0xFFCDDAEA);
  static const Color error = Color(0xFFC0392B);
  static const Color success = Color(0xFFC0392B);
  static const Color divider = Color(0xFF2C3E50);

  /// Blue
  static const Color blue = Color(0xFF4A7FC1);
  static const Color blueDark = Color(0xFF3A6BAD);
  static const Color blueLight = Color(0xFFEBF3FC);
  static Color blueRing = Color(0xFF4A7FC1).withValues(alpha: 0.16);

  static const Color blue_1 = Color(0xFF1A6FBF);
  static const Color blueDark_1 = Color(0xFF145A9E);
  static const Color blueLight_1 = Color(0xFF5BADEC);
  static const Color blueDark_2 = Color(0xFF0f2d52);
  
  static const Color textBlue = Color(0xFF93C5FD);
  static const Color blue2 = Color(0xFF1a2536);
  static const Color blueE8F2FB = Color(0xFFE8F2FB);
  static const Color blue1A4A8A = Color(0xFF1A4A8A);

  /// Others
  static const Color green = Color(0xFF16A34A);
  static const Color greenLight = Color(0xFFDCFCE7);

  static const Color red = Color(0xFFDC2626);
  static const Color redLight = Color(0xFFFEE2E2);

  static const Color orange = Color(0xFFD97706);
  static const Color purple = Color(0xFF7C3AED);

  static const Color colorF0F4F8 = Color(0xFFF0F4F8);

}
