import 'package:flutter/widgets.dart';

/// Responsive breakpoints used for phones, tablets, and large screens.
class Breakpoints {
  Breakpoints._();

  static const double tablet = 700;
  static const double desktop = 1100;

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= tablet;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= desktop;
  }
}

