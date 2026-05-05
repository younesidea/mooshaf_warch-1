import 'dart:convert';
import 'package:flutter/services.dart';

class QuranText {
  static final Map<int, List<Map<String, dynamic>>> _quran = {};
  static bool _loaded = false;

  static Future<void> loadQuran() async {
    if (_loaded) return;
    final jsonString = await rootBundle.loadString('assets/data/quran.json');
    final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
    _quran.clear();
    for (final entry in jsonMap.entries) {
      final surahNumber = int.parse(entry.key);
      final surahList = (entry.value as List)
          .map((ayah) => Map<String, dynamic>.from(ayah as Map))
          .toList();
      _quran[surahNumber] = surahList;
    }
    _loaded = true;
  }

  static List<Map<String, dynamic>> getSurah(int surahNumber) {
    return _quran[surahNumber] ?? [];
  }

  static int getAyahCount(int surahNumber) {
    return _quran[surahNumber]?.length ?? 0;
  }

  static List<Map<String, dynamic>> get allSurahs {
    final list = _quran.entries
        .map((entry) => <String, dynamic>{
              'number': entry.key,
              'name': getSurahName(entry.key),
              'ayahCount': entry.value.length,
            })
        .toList();
    list.sort((a, b) => (a['number'] as int).compareTo(b['number'] as int));
    return list;
  }

  static const Map<int, Map<String, int>> juzStarts = {
    1: {'surah': 1, 'ayah': 1},
    2: {'surah': 2, 'ayah': 142},
    3: {'surah': 2, 'ayah': 253},
    4: {'surah': 3, 'ayah': 93},
    5: {'surah': 4, 'ayah': 24},
    6: {'surah': 4, 'ayah': 148},
    7: {'surah': 5, 'ayah': 82},
    8: {'surah': 6, 'ayah': 111},
    9: {'surah': 7, 'ayah': 88},
    10: {'surah': 8, 'ayah': 41},
    11: {'surah': 9, 'ayah': 93},
    12: {'surah': 11, 'ayah': 6},
    13: {'surah': 12, 'ayah': 53},
    14: {'surah': 15, 'ayah': 1},
    15: {'surah': 17, 'ayah': 1},
    16: {'surah': 18, 'ayah': 75},
    17: {'surah': 21, 'ayah': 1},
    18: {'surah': 23, 'ayah': 1},
    19: {'surah': 25, 'ayah': 21},
    20: {'surah': 27, 'ayah': 56},
    21: {'surah': 29, 'ayah': 46},
    22: {'surah': 33, 'ayah': 31},
    23: {'surah': 36, 'ayah': 28},
    24: {'surah': 39, 'ayah': 32},
    25: {'surah': 41, 'ayah': 47},
    26: {'surah': 46, 'ayah': 1},
    27: {'surah': 51, 'ayah': 31},
    28: {'surah': 58, 'ayah': 1},
    29: {'surah': 67, 'ayah': 1},
    30: {'surah': 78, 'ayah': 1},
  };

  static List<Map<String, dynamic>> get juzList {
    return juzStarts.entries.map((entry) {
      final surahNum = entry.value['surah']!;
      return {
        'number': entry.key,
        'surahNumber': surahNum,
        'ayahNumber': entry.value['ayah']!,
        'surahName': getSurahName(surahNum),
      };
    }).toList();
  }

  static String getSurahName(int number) {
    const names = {
      1: 'الفاتحة',
      2: 'البقرة',
      3: 'آل عمران',
      4: 'النساء',
      5: 'المائدة',
      6: 'الأنعام',
      7: 'الأعراف',
      8: 'الأنفال',
      9: 'التوبة',
      10: 'يونس',
      11: 'هود',
      12: 'يوسف',
      13: 'الرعد',
      14: 'إبراهيم',
      15: 'الحجر',
      16: 'النحل',
      17: 'الإسراء',
      18: 'الكهف',
      19: 'مريم',
      20: 'طه',
      21: 'الأنبياء',
      22: 'الحج',
      23: 'المؤمنون',
      24: 'النور',
      25: 'الفرقان',
      26: 'الشعراء',
      27: 'النمل',
      28: 'القصص',
      29: 'العنكبوت',
      30: 'الروم',
      31: 'لقمان',
      32: 'السجدة',
      33: 'الأحزاب',
      34: 'سبأ',
      35: 'فاطر',
      36: 'يس',
      37: 'الصافات',
      38: 'ص',
      39: 'الزمر',
      40: 'غافر',
      41: 'فصلت',
      42: 'الشورى',
      43: 'الزخرف',
      44: 'الدخان',
      45: 'الجاثية',
      46: 'الأحقاف',
      47: 'محمد',
      48: 'الفتح',
      49: 'الحجرات',
      50: 'ق',
      51: 'الذاريات',
      52: 'الطور',
      53: 'النجم',
      54: 'القمر',
      55: 'الرحمن',
      56: 'الواقعة',
      57: 'الحديد',
      58: 'المجادلة',
      59: 'الحشر',
      60: 'الممتحنة',
      61: 'الصف',
      62: 'الجمعة',
      63: 'المنافقون',
      64: 'التغابن',
      65: 'الطلاق',
      66: 'التحريم',
      67: 'الملك',
      68: 'القلم',
      69: 'الحاقة',
      70: 'المعارج',
      71: 'نوح',
      72: 'الجن',
      73: 'المزمل',
      74: 'المدثر',
      75: 'القيامة',
      76: 'الإنسان',
      77: 'المرسلات',
      78: 'النبأ',
      79: 'النازعات',
      80: 'عبس',
      81: 'التكوير',
      82: 'الانفطار',
      83: 'المطففين',
      84: 'الانشقاق',
      85: 'البروج',
      86: 'الطارق',
      87: 'الأعلى',
      88: 'الغاشية',
      89: 'الفجر',
      90: 'البلد',
      91: 'الشمس',
      92: 'الليل',
      93: 'الضحى',
      94: 'الشرح',
      95: 'التين',
      96: 'العلق',
      97: 'القدر',
      98: 'البينة',
      99: 'الزلزلة',
      100: 'العاديات',
      101: 'القارعة',
      102: 'التكاثر',
      103: 'العصر',
      104: 'الهمزة',
      105: 'الفيل',
      106: 'قريش',
      107: 'الماعون',
      108: 'الكوثر',
      109: 'الكافرون',
      110: 'النصر',
      111: 'المسد',
      112: 'الإخلاص',
      113: 'الفلق',
      114: 'الناس',
    };
    return names[number] ?? 'سورة $number';
  }
}
