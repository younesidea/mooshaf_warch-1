import 'dart:convert';
import 'package:flutter/services.dart';
import 'app_provider.dart';
import 'database_helper.dart';

class SearchService {
  static final SearchService _instance = SearchService._internal();
  factory SearchService() => _instance;

  SearchService._internal();

  // تحميل بيانات القرآن من ملف JSON
  Future<List<QuranAyah>> loadQuranData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/quran.json');
      final jsonResponse = json.decode(jsonString) as List;

      return jsonResponse.map((item) => QuranAyah(
        id: item['id'],
        surah: item['surah'],
        ayah: item['ayah'],
        text: item['text'],
        tafsir: item['tafsir'] ?? '',
        page: item['page'],
        juz: item['juz'],
        hizbQuarter: item['hizbQuarter'],
        sajda: item['sajda'],
        ruku: item['ruku'],
        manzil: item['manzil'],
        nuzul: item['nuzul'],
      )).toList();
    } catch (e) {
      print('Error loading Quran data: $e');
      return [];
    }
  }

  // البحث عن كلمة في القرآن
  Future<List<QuranAyah>> searchWord(String word, {bool caseSensitive = false}) async {
    try {
      final quranData = await loadQuranData();
      final searchTerm = caseSensitive ? word : word.toLowerCase();

      return quranData.where((ayah) {
        final text = caseSensitive ? ayah.text : ayah.text.toLowerCase();
        return text.contains(searchTerm);
      }).toList();
    } catch (e) {
      print('Error searching word: $e');
      return [];
    }
  }

  // البحث عن كلمة في التفسير
  Future<List<QuranAyah>> searchInTafsir(String word, {bool caseSensitive = false}) async {
    try {
      final quranData = await loadQuranData();
      final searchTerm = caseSensitive ? word : word.toLowerCase();

      return quranData.where((ayah) {
        final tafsir = caseSensitive ? ayah.tafsir : ayah.tafsir.toLowerCase();
        return tafsir.contains(searchTerm);
      }).toList();
    } catch (e) {
      print('Error searching in tafsir: $e');
      return [];
    }
  }

  // البحث المتقدم
  Future<List<QuranAyah>> advancedSearch({
    String? word,
    String? tafsirWord,
    int? surahNumber,
    int? fromAyah,
    int? toAyah,
    int? fromPage,
    int? toPage,
    bool inTafsirOnly = false,
    bool inTextOnly = false,
    bool caseSensitive = false,
  }) async {
    try {
      final quranData = await loadQuranData();
      List<QuranAyah> results = [];

      for (final ayah in quranData) {
        bool match = true;

        // فلترة حسب رقم السورة
        if (surahNumber != null && ayah.surah != surahNumber) {
          match = false;
        }

        // فلترة حسب نطاق الآيات
        if (fromAyah != null && ayah.ayah < fromAyah) {
          match = false;
        }

        if (toAyah != null && ayah.ayah > toAyah) {
          match = false;
        }

        // فلترة حسب نطاق الصفحات
        if (fromPage != null && ayah.page < fromPage) {
          match = false;
        }

        if (toPage != null && ayah.page > toPage) {
          match = false;
        }

        // البحث في النص أو التفسير
        if (match && word != null) {
          final searchTerm = caseSensitive ? word : word.toLowerCase();
          final text = caseSensitive ? ayah.text : ayah.text.toLowerCase();
          final tafsir = caseSensitive ? ayah.tafsir : ayah.tafsir.toLowerCase();

          if (inTafsirOnly) {
            if (!tafsir.contains(searchTerm)) {
              match = false;
            }
          } else if (inTextOnly) {
            if (!text.contains(searchTerm)) {
              match = false;
            }
          } else {
            if (!text.contains(searchTerm) && !tafsir.contains(searchTerm)) {
              match = false;
            }
          }
        }

        // البحث في التفسير فقط
        if (match && tafsirWord != null) {
          final searchTerm = caseSensitive ? tafsirWord : tafsirWord.toLowerCase();
          final tafsir = caseSensitive ? ayah.tafsir : ayah.tafsir.toLowerCase();

          if (!tafsir.contains(searchTerm)) {
            match = false;
          }
        }

        if (match) {
          results.add(ayah);
        }
      }

      return results;
    } catch (e) {
      print('Error in advanced search: $e');
      return [];
    }
  }

  // الحصول على السور التي تحتوي على كلمة معينة
  Future<List<int>> getSurahsWithWord(String word) async {
    try {
      final results = await searchWord(word);
      return results.map((ayah) => ayah.surah).toSet().toList();
    } catch (e) {
      print('Error getting surahs with word: $e');
      return [];
    }
  }

  // الحصول على صفحات تحتوي على كلمة معينة
  Future<List<int>> getPagesWithWord(String word) async {
    try {
      final results = await searchWord(word);
      return results.map((ayah) => ayah.page).toSet().toList();
    } catch (e) {
      print('Error getting pages with word: $e');
      return [];
    }
  }

  // الحصول على الآيات المتعلقة بموضوع معين (باستخدام التفسير)
  Future<List<QuranAyah>> getAyahsByTopic(String topic) async {
    try {
      // البحث في التفسير عن الكلمات الرئيسية للموضوع
      final results = await searchInTafsir(topic);

      // إضافة نتيجة البحث في النص أيضاً إذا كانت الكلمة موجودة
      final textResults = await searchWord(topic);

      // دمج النتائج وإزالة التكرارات
      final allResults = [...results, ...textResults];
      final uniqueResults = allResults.toSet().toList();

      return uniqueResults;
    } catch (e) {
      print('Error getting ayahs by topic: $e');
      return [];
    }
  }

  // الحصول على الآيات التي تحتوي على كلمات متعددة
  Future<List<QuranAyah>> searchWithMultipleWords(List<String> words, {bool allWordsMustExist = true}) async {
    try {
      List<QuranAyah> results = [];

      if (allWordsMustExist) // يجب أن تحتوي الآية على كل الكلمات
      {
        // ابدأ بالكلمة الأولى
        results = await searchWord(words.first);

        // قم بالتصفية باستباقية مع كل الكلمات المتبقية
        for (int i = 1; i < words.length; i++) {
          final wordResults = await searchWord(words[i]);
          results.retainWhere((ayah) => wordResults.contains(ayah));
        }
      } 
      else // يجب أن تحتوي الآية على كلمة واحدة على الأقل
      {
        // ابحث عن كل كلمة وحفظ النتائج
        for (final word in words) {
          final wordResults = await searchWord(word);
          results.addAll(wordResults);
        }

        // إزالة التكرارات
        results = results.toSet().toList();
      }

      return results;
    } catch (e) {
      print('Error searching with multiple words: $e');
      return [];
    }
  }
}
