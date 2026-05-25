import 'package:flutter/animation.dart';

class AppAnimations {
  // Durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration medium = Duration(milliseconds: 500);
  static const Duration long = Duration(milliseconds: 800);

  // Curves
  static const Curve standard = Curves.easeInOut;
  static const Curve decelerate = Curves.easeOut;
  static const Curve accelerate = Curves.easeIn;
  static const Curve bounce = Curves.elasticOut;
  static const Curve sharp = Curves.easeInOutCubic;

  // Default animation curve for page transitions
  static const Curve pageTransition = Curves.easeInOutCubic;

  // Default animation curve for dialogs
  static const Curve dialogTransition = Curves.easeOutBack;

  // Default animation curve for bottom sheets
  static const Curve bottomSheetTransition = Curves.easeOutCubic;
}
