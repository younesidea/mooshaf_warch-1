import 'package:flutter/material.dart';

class AppConstants {
  // أرقام الإصدار
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  // الألوان الرئيسية للتطبيق
  static const MaterialColor primaryColor = MaterialColor(0xFF2E7D32, {
    50: Color(0xFFE8F5E9),
    100: Color(0xFFC8E6C9),
    200: Color(0xFFA5D6A7),
    300: Color(0xFF81C784),
    400: Color(0xFF66BB6A),
    500: Color(0xFF4CAF50),
    600: Color(0xFF43A047),
    700: Color(0xFF388E3C),
    800: Color(0xFF2E7D32),
    900: Color(0xFF1B5E20),
  });

  static const MaterialColor secondaryColor = MaterialColor(0xFF8BC34A, {
    50: Color(0xFFF1F8E9),
    100: Color(0xFFDCEDC8),
    200: Color(0xFFC5E1A5),
    300: Color(0xFFAED581),
    400: Color(0xFF9CCC65),
    500: Color(0xFF8BC34A),
    600: Color(0xFF7CB342),
    700: Color(0xFF689F38),
    800: Color(0xFF558B2F),
    900: Color(0xFF33691E),
  });

  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color textColor = Color(0xFF212121);
  static const Color accentColor = Color(0xFF4CAF50);

  // المسارات
  static const String assetsPath = 'assets';
  static const String fontsPath = 'assets/fonts';
  static const String imagesPath = 'assets/images';
  static const String soundsPath = 'assets/sounds';
  static const String dataPath = 'assets/data';

  // أوقات التأخير
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 200);

  // أحجام الخطوط
  static const double textSizeSmall = 14.0;
  static const double textSizeMedium = 16.0;
  static const double textSizeLarge = 18.0;
  static const double textSizeXLarge = 20.0;
  static const double textSizeXXLarge = 24.0;

  // المسافات
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double spacingXLarge = 32.0;
}
