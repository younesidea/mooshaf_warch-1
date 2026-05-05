import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class AppSettings {
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyFontSize = 'font_size';
  static const String _keyNightMode = 'night_mode';
  static const String _keyAudioEnabled = 'audio_enabled';
  static const String _keyReciter = 'reciter';
  static const String _keyTranslation = 'translation';

  // الحصول على وضع الثيم
  static Future<ThemeMode> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_keyThemeMode) ?? 0;
    return ThemeMode.values[themeIndex];
  }

  // حفظ وضع الثيم
  static Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyThemeMode, mode.index);
  }

  // الحصول على حجم الخط
  static Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyFontSize) ?? 16.0;
  }

  // حفظ حجم الخط
  static Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, size);
  }

  // الحصول على وضع الليل
  static Future<bool> getNightMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyNightMode) ?? false;
  }

  // حفظ وضع الليل
  static Future<void> setNightMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNightMode, enabled);
  }

  // الحصول على حالة الصوت
  static Future<bool> getAudioEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAudioEnabled) ?? true;
  }

  // حفظ حالة الصوت
  static Future<void> setAudioEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAudioEnabled, enabled);
  }

  // الحصول على قارئ القرآن
  static Future<String> getReciter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyReciter) ?? 'default';
  }

  // حفظ قارئ القرآن
  static Future<void> setReciter(String reciter) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyReciter, reciter);
  }

  // الحصول على الترجمة
  static Future<String> getTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTranslation) ?? 'none';
  }

  // حفظ الترجمة
  static Future<void> setTranslation(String translation) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTranslation, translation);
  }
}
