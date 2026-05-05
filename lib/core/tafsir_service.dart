import 'dart:convert';
import 'package:flutter/services.dart';
import 'app_provider.dart';

class TafsirService {
  static final TafsirService _instance = TafsirService._internal();
  factory TafsirService() => _instance;

  TafsirService._internal();

  // تحميل بيانات التفسير من ملف JSON
  Future<Map<String, dynamic>> loadTafsirData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/tafsir.json');
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      print('Error loading tafsir data: $e');
      return {};
    }
  }

  // الحصول على تفسير آية معينة
  Future<String?> getAyahTafsir(int surah, int ayah) async {
    try {
      final tafsirData = await loadTafsirData();

      // البحث عن التفسير حسب رقم السورة والآية
      final surahKey = 'sura$surah';
      if (tafsirData.containsKey(surahKey)) {
        final ayat = tafsirData[surahKey] as Map<String, dynamic>;
        final ayahKey = 'aya$ayah';
        if (ayat.containsKey(ayahKey)) {
          return ayat[ayahKey] as String;
        }
      }

      return null;
    } catch (e) {
      print('Error getting ayah tafsir: $e');
      return null;
    }
  }

  // الحصول على تفسير سورة كاملة
  Future<Map<String, dynamic>?> getSurahTafsir(int surah) async {
    try {
      final tafsirData = await loadTafsirData();
      final surahKey = 'sura$surah';

      if (tafsirData.containsKey(surahKey)) {
        return tafsirData[surahKey] as Map<String, dynamic>;
      }

      return null;
    } catch (e) {
      print('Error getting surah tafsir: $e');
      return null;
    }
  }

  // الحصول على التفسير حسب الموضوع
  Future<Map<String, List<Map<String, dynamic>>>> getTafsirByTopic(String topic) async {
    try {
      final tafsirData = await loadTafsirData();
      final results = <String, List<Map<String, dynamic>>>{};

      // البحث في التفسير عن الكلمة المفتاحية
      tafsirData.forEach((surahKey, ayat) {
        final surahNumber = int.parse(surahKey.replaceFirst('sura', ''));
        final ayatList = ayat as Map<String, dynamic>;

        for (final ayahKey in ayatList.keys) {
          final ayahNumber = int.parse(ayahKey.replaceFirst('aya', ''));
          final tafsirText = ayatList[ayahKey] as String;

          if (tafsirText.toLowerCase().contains(topic.toLowerCase())) {
            // إذا لم يكن الموضوع موجوداً في النتائج، أضف قائمة جديدة
            if (!results.containsKey(topic)) {
              results[topic] = [];
            }

            // أضف الآية إلى النتائج
            results[topic]!.add({
              'surah': surahNumber,
              'ayah': ayahNumber,
              'tafsir': tafsirText,
            });
          }
        }
      });

      return results;
    } catch (e) {
      print('Error getting tafsir by topic: $e');
      return {};
    }
  }

  // الحصول على التفسيرات المتعلقة بموضوعات متعددة
  Future<Map<String, List<Map<String, dynamic>>>> getTafsirByMultipleTopics(List<String> topics) async {
    try {
      final results = <String, List<Map<String, dynamic>>>{};

      // البحث عن كل موضوع على حدة
      for (final topic in topics) {
        final topicResults = await getTafsirByTopic(topic);
        results.addAll(topicResults);
      }

      return results;
    } catch (e) {
      print('Error getting tafsir by multiple topics: $e');
      return {};
    }
  }

  // الحصول على الآيات التي تحتوي على كلمات معينة في التفسير
  Future<List<Map<String, dynamic>>> searchTafsir(String keyword) async {
    try {
      final tafsirData = await loadTafsirData();
      final results = <Map<String, dynamic>>[];

      // البحث في التفسير عن الكلمة المفتاحية
      tafsirData.forEach((surahKey, ayat) {
        final surahNumber = int.parse(surahKey.replaceFirst('sura', ''));
        final ayatList = ayat as Map<String, dynamic>;

        for (final ayahKey in ayatList.keys) {
          final ayahNumber = int.parse(ayahKey.replaceFirst('aya', ''));
          final tafsirText = ayatList[ayahKey] as String;

          if (tafsirText.toLowerCase().contains(keyword.toLowerCase())) {
            results.add({
              'surah': surahNumber,
              'ayah': ayahNumber,
              'tafsir': tafsirText,
            });
          }
        }
      });

      return results;
    } catch (e) {
      print('Error searching tafsir: $e');
      return [];
    }
  }

  // الحصول على ملخص تفسير السورة
  Future<String?> getSurahSummary(int surah) async {
    try {
      final tafsirData = await loadTafsirData();
      final surahKey = 'sura$surah';

      if (tafsirData.containsKey(surahKey)) {
        final surahData = tafsirData[surahKey] as Map<String, dynamic>;

        // البحث عن ملخص السورة (إذا كان موجوداً)
        if (surahData.containsKey('summary')) {
          return surahData['summary'] as String;
        }

        // إذا لم يوجد ملخص، قم بإنشاء ملخص من أول آية
        final firstAyahKey = surahData.keys.firstWhere(
          (key) => key.startsWith('aya'),
          orElse: () => '',
        );

        if (firstAyahKey.isNotEmpty) {
          return surahData[firstAyahKey] as String;
        }
      }

      return null;
    } catch (e) {
      print('Error getting surah summary: $e');
      return null;
    }
  }

  // الحصول على معلومات السورة من التفسير
  Future<Map<String, dynamic>?> getSurahInfo(int surah) async {
    try {
      final tafsirData = await loadTafsirData();
      final surahKey = 'sura$surah';

      if (tafsirData.containsKey(surahKey)) {
        final surahData = tafsirData[surahKey] as Map<String, dynamic>;

        // إزالة الآيات من المعلومات
        final info = Map<String, dynamic>.from(surahData);
        info.removeWhere((key, value) => key.startsWith('aya'));

        return info;
      }

      return null;
    } catch (e) {
      print('Error getting surah info: $e');
      return null;
    }
  }
}
