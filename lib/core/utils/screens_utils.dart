@Deprecated('Do not use this file directly. Use core.dart instead.')
library;
import 'package:flutter/material.dart';

extension ScreenUtil on BuildContext {
  double get w => MediaQuery.of(this).size.width;
  double get h => MediaQuery.of(this).size.height;

  // Additional useful utilities
  double get aspectRatio => MediaQuery.of(this).size.aspectRatio;
  double get statusBarHeight => MediaQuery.of(this).padding.top;
  double get bottomBarHeight => MediaQuery.of(this).padding.bottom;

  // Responsive width percentage
  double widthPercent(double percent) => w * (percent / 100);

  // Responsive height percentage
  double heightPercent(double percent) => h * (percent / 100);

  // Responsive font size based on screen width
  double sp(double size) => w / 375 * size;
}
