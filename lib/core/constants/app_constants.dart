library;

import 'package:flutter/material.dart';

class AppColors {
  // الألوان الأساسية — أخضر إسلامي فاخر
  static const Color primary = Color(0xFF1A6B3C);
  static const Color primaryLight = Color(0xFF2E8B57);
  static const Color primaryDark = Color(0xFF0F3D22);
  static const Color primaryDeep = Color(0xFF0A2E18);

  // الذهبي الفاخر
  static const Color secondary = Color(0xFFD4AF37);
  static const Color secondaryLight = Color(0xFFE8C96A);
  static const Color secondaryDark = Color(0xFFB8920A);
  static const Color secondaryGlow = Color(0xFFF0D060);

  // خلفيات الوضع الفاتح
  static const Color background = Color(0xFFF8F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0EDE8);
  static const Color cardLight = Color(0xFFFFFFFF);

  // خلفيات الوضع الداكن
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkCard = Color(0xFF1E2530);
  static const Color darkCardVariant = Color(0xFF242C38);
  static const Color darkBorder = Color(0xFF30363D);

  // حالات
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF4FC3F7);

  // نصوص
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF5A6478);
  static const Color textMuted = Color(0xFF9AA3AF);
  static const Color textDarkPrimary = Color(0xFFE8EDF3);
  static const Color textDarkSecondary = Color(0xFFA0AABB);

  // تدرجات جاهزة
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1A6B3C), Color(0xFF0F3D22)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFE8C96A), Color(0xFFD4AF37), Color(0xFFB8920A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0D1117), Color(0xFF161B22)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E2A1E), Color(0xFF152215)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTextStyles {
  static const String amiri = 'Amiri';

  static const TextStyle displayLarge = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    fontFamily: amiri,
    letterSpacing: 0.5,
    height: 1.3,
  );

  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    fontFamily: amiri,
    letterSpacing: 0.5,
  );

  static const TextStyle headline2 = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    fontFamily: amiri,
  );

  static const TextStyle headline3 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    fontFamily: amiri,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.normal,
    fontFamily: amiri,
    height: 2.0,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    fontFamily: amiri,
    height: 1.8,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    fontFamily: amiri,
    height: 1.6,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    fontFamily: amiri,
    color: AppColors.textMuted,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontFamily: amiri,
    letterSpacing: 0.3,
  );
}

class AppDimens {
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  static const double marginXS = 4.0;
  static const double marginS = 8.0;
  static const double marginM = 16.0;
  static const double marginL = 24.0;
  static const double marginXL = 32.0;

  static const double borderRadiusS = 8.0;
  static const double borderRadiusM = 14.0;
  static const double borderRadiusL = 20.0;
  static const double borderRadiusXL = 28.0;
  static const double borderRadiusRound = 100.0;

  static const double elevationS = 2.0;
  static const double elevationM = 6.0;
  static const double elevationL = 12.0;
  static const double elevationXL = 20.0;

  static const double iconSizeXS = 16.0;
  static const double iconSizeS = 20.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  static const double iconSizeXXL = 64.0;
}
