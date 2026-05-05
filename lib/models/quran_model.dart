class Surah {
  final int number;
  final String name;
  final String englishName;
  final int numberOfAyahs;
  final int revelationType;
  final int pageNumber;

  Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.numberOfAyahs,
    required this.revelationType,
    required this.pageNumber,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['number'],
      name: json['name'],
      englishName: json['englishName'],
      numberOfAyahs: json['numberOfAyahs'],
      revelationType: json['revelationType'] == 'Meccan' ? 0 : 1,
      pageNumber: json['pageNumber'] ?? 1,
    );
  }
}

class Ayah {
  final int surahNumber;
  final int ayahNumber;
  final String text;
  final String tafsir;
  final int pageNumber;
  final int wordCount;

  Ayah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
    required this.tafsir,
    required this.pageNumber,
    required this.wordCount,
  });
}

class Bookmark {
  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String timestamp;

  Bookmark({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'surah_number': surahNumber,
      'ayah_number': ayahNumber,
      'surah_name': surahName,
      'timestamp': timestamp,
    };
  }
}

class ReadingProgress {
  final int surahNumber;
  final int ayahNumber;
  final int pageNumber;
  final String timestamp;

  ReadingProgress({
    required this.surahNumber,
    required this.ayahNumber,
    this.pageNumber = 1,
    required this.timestamp,
  });
}
