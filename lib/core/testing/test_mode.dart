import 'package:flutter/widgets.dart';

/// True when the app is running under `flutter test`.
bool isWidgetTest() {
  final binding = WidgetsBinding.instance;
  return binding.runtimeType.toString().contains('TestWidgetsFlutterBinding');
}

