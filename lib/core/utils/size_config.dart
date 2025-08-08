import 'package:flutter/widgets.dart';

class SizeConfig {
  static MediaQueryData? _mediaQueryData;
  static double _screenWidth = 375.0; // Default width
  static double _screenHeight = 812.0; // Default height
  static bool _isInitialized = false;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    _screenWidth = _mediaQueryData!.size.width;
    _screenHeight = _mediaQueryData!.size.height;
    _isInitialized = true;
  }

  static double get screenWidth => _screenWidth;
  static double get screenHeight => _screenHeight;
  static bool get isInitialized => _isInitialized;

  static double text(double size) => size * _screenWidth / 375;
  static double width(double size) => size * _screenWidth / 375;
  static double height(double size) => size * _screenHeight / 812;
}
