import 'package:flutter/material.dart';


class ResponsiveUtils {
  static MediaQueryData? _mediaQueryData;
  static double screenWidth = 375.0;
  static double screenHeight = 812.0;

  
  // Design baseline width (usually iPhone 11/12/13/14/15 width)
  static const double _baseWidth = 375.0;

  static void init(BuildContext context) {
    try {
      _mediaQueryData = MediaQuery.of(context);
      screenWidth = _mediaQueryData!.size.width;
      screenHeight = _mediaQueryData!.size.height;
    } catch (_) {
      // Safe defaults
    }
  }

  /// Scale font size based on screen width
  /// [size] is the font size from design (baseline 375px)
  static double sp(double size) {
    return (size * (screenWidth / _baseWidth));
  }

  /// Scale dimension based on screen width
  static double w(double size) {
    return (size * (screenWidth / _baseWidth));
  }

  /// Scale dimension based on screen height
  static double h(double size) {
    return (size * (screenHeight / 812.0)); // 812 is baseline height
  }
  
  /// Helper to get a percentage of screen width
  static double pw(double percent) {
    return screenWidth * (percent / 100);
  }
  
  /// Helper to get a percentage of screen height
  static double ph(double percent) {
    return screenHeight * (percent / 100);
  }
}

/// Extension for easy access in widgets
extension ResponsiveExtension on num {
  double get sp => ResponsiveUtils.sp(toDouble());
  double get w => ResponsiveUtils.w(toDouble());
  double get h => ResponsiveUtils.h(toDouble());
  double get pw => ResponsiveUtils.pw(toDouble());
  double get ph => ResponsiveUtils.ph(toDouble());
}
