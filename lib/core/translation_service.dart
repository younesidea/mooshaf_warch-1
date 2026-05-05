import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'app_provider.dart';

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;

  TranslationService._internal();

  // قائمة الترجمات المتاحة
  static const List<Map<String, dynamic>> availableTranslations = [
    {
      'id': 'none',
      'name': 'بدون ترجمة',
      'language': 'العربية',
      'file': '',
    },
    {
      'id': 'english',
      'name': 'الإنجليزية',
      'language': 'English',
      'file': 'translations/en.json',
    },
    {
      'id': 'french',
      'name': 'الفرنسية',
      'language': 'Français',
      'file': 'translations/fr.json',
    },
    {
      'id': 'urdu',
      'name': 'الأردية',
      'language': 'اردو',
      'file': 'translations/ur.json',
    },
    {
      'id': 'turkish',
      'name': 'التركية',
      'language': 'Türkçe',
      'file': 'translations/tr.json',
    },
    {
      'id': 'indonesian',
      'name': 'الإندونيسية',
      'language': 'Bahasa Indonesia',
      'file': 'translations/id.json',
    },
  ];

  // تخزين الترجمات المحملة
  final Map<String, Map<String, dynamic>> _loadedTranslations = {};

  // الحصول على الترجمة لآية معينة
  Future<String?> getTranslation(int surah, int ayah, String translationId) async {
    try {
      // إذا كانت الترجمة مخصصة أو غير متاحة، ارجع null
      if (translationId == 'none' || !availableTranslations.any((t) => t['id'] == translationId)) {
        return null;
      }

      // إذا كانت الترجمة محملة مسبقاً، احصل عليها من التخزين المؤقت
      if (_loadedTranslations.containsKey(translationId)) {
        final translation = _loadedTranslations[translationId];
        return _getAyahTranslation(translation!, surah, ayah);
      }

      // ابحث عن معلومات الترجمة
      final translationInfo = availableTranslations.firstWhere((t) => t['id'] == translationId);

      // إذا لم يكن هناك ملف محلي، جربه من الإنترنت
      if (translationInfo['file'].isEmpty) {
        return null;
      }

      // تحميل الترجمة من ملف محلي
      final translationData = await _loadLocalTranslation(translationInfo['file']);

      if (translationData != null) {
        _loadedTranslations[translationId] = translationData;
        return _getAyahTranslation(translationData!, surah, ayah);
      }

      return null;
    } catch (e) {
      print('Error getting translation: $e');
      return null;
    }
  }

  // تحميل الترجمة من ملف محلي
  Future<Map<String, dynamic>?> _loadLocalTranslation(String filePath) async {
    try {
      final jsonString = await rootBundle.loadString(filePath);
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      print('Error loading local translation: $e');
      return null;
    }
  }

  // الحصول على ترجمة آية محددة من بيانات الترجمة
  String? _getAyahTranslation(Map<String, dynamic> translation, int surah, int ayah) {
    try {
      // البحث عن الترجمة حسب رقم السورة والآية
      final surahKey = 'sura$surah';
      if (translation.containsKey(surahKey)) {
        final ayat = translation[surahKey] as Map<String, dynamic>;
        final ayahKey = 'aya$ayah';
        if (ayat.containsKey(ayahKey)) {
          return ayat[ayahKey] as String;
        }
      }
      return null;
    } catch (e) {
      print('Error getting ayah translation: $e');
      return null;
    }
  }

  // الحصول على جميع الترجمات المتاحة
  List<Map<String, dynamic>> getAvailableTranslations() {
    return availableTranslations;
  }

  // الحصول على اسم الترجمة
  String getTranslationName(String translationId) {
    final translation = availableTranslations.firstWhere(
      (t) => t['id'] == translationId,
      orElse: () => {'name': 'غير معروف'},
    );
    return translation['name'];
  }

  // الحصول على لغة الترجمة
  String getTranslationLanguage(String translationId) {
    final translation = availableTranslations.firstWhere(
      (t) => t['id'] == translationId,
      orElse: () => {'language': 'غير معروف'},
    );
    return translation['language'];
  }

  // تحميل كل الترجمات مسبقاً (لتحسين الأداء)
  Future<void> preloadTranslations() async {
    for (final translation in availableTranslations) {
      if (translation['id'] != 'none' && translation['file'].isNotEmpty) {
        await getTranslation(1, 1, translation['id']); // تحميل الترجمة بدون عرضها
      }
    }
  }
}
