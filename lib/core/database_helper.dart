import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';
import '../models/quran_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  // الحصول على قاعدة البيانات
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // تهيئة قاعدة البيانات
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'mooshaf_warch.db');

    return await openDatabase(
      path,
      version: 2, // ترقية الإصدار
      onCreate: (db, version) {
        // إنشاء جدول القرآن
        db.execute("""
          CREATE TABLE quran(
            id INTEGER PRIMARY KEY,
            surah INTEGER,
            ayah INTEGER,
            text TEXT,
            tafsir TEXT,
            page INTEGER,
            juz INTEGER,
            hizbQuarter INTEGER,
            sajda BOOLEAN,
            ruku INTEGER,
            manzil INTEGER,
            nuzul INTEGER
          )
        """);

        // إنشاء جدول الإشارات
        db.execute("""
          CREATE TABLE bookmarks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah INTEGER,
            ayah INTEGER,
            title TEXT,
            note TEXT,
            dateAdded TEXT,
            color TEXT
          )
        """);

        // إنشاء جدول التاريخ
        db.execute("""
          CREATE TABLE history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah INTEGER,
            ayah INTEGER,
            dateAccessed TEXT
          )
        """);

        // إنشاء جدول المفضلات
        db.execute("""
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah INTEGER,
            ayah INTEGER
          )
        """);

        // إنشاء جدول الإعدادات
        db.execute("""
          CREATE TABLE settings(
            key TEXT PRIMARY KEY,
            value TEXT
          )
        """);

        // إنشاء جدول التقدم في القراءة
        db.execute("""
          CREATE TABLE reading_progress(
            id INTEGER PRIMARY KEY,
            surah INTEGER,
            ayah INTEGER,
            page INTEGER,
            timestamp TEXT
          )
        """);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("""
            CREATE TABLE IF NOT EXISTS reading_progress(
              id INTEGER PRIMARY KEY,
              surah INTEGER,
              ayah INTEGER,
              page INTEGER,
              timestamp TEXT
            )
          """);
        }
      },
    );
  }

  // حفظ التقدم في القراءة
  Future<void> saveProgress(int surah, int ayah, {int page = 1}) async {
    final db = await database;
    await db.delete('reading_progress'); // الاحتفاظ بآخر موضع فقط
    await db.insert('reading_progress', {
      'id': 1,
      'surah': surah,
      'ayah': ayah,
      'page': page,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // الحصول على التقدم في القراءة
  Future<ReadingProgress?> getProgress() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('reading_progress', limit: 1);
    if (maps.isNotEmpty) {
      return ReadingProgress(
        surahNumber: maps[0]['surah'] ?? 1,
        ayahNumber: maps[0]['ayah'] ?? 1,
        pageNumber: maps[0]['page'] ?? 1,
        timestamp: maps[0]['timestamp'] ?? '',
      );
    }
    return null;
  }

  // إضافة آية إلى قاعدة البيانات
  Future<void> insertAyah(Map<String, dynamic> ayah) async {
    final db = await database;
    await db.insert(
      'quran',
      ayah,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // الحصول على آية معينة
  Future<Map<String, dynamic>?> getAyah(int surah, int ayah) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'quran',
      where: 'surah = ? AND ayah = ?',
      whereArgs: [surah, ayah],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // الحصول على جميع الآيات في سورة معينة
  Future<List<Map<String, dynamic>>> getSurahAyahs(int surah) async {
    final db = await database;
    return db.query(
      'quran',
      where: 'surah = ?',
      whereArgs: [surah],
      orderBy: 'ayah',
    );
  }

  // إضافة إشارة
  Future<int> insertBookmark(Map<String, dynamic> bookmark) async {
    final db = await database;
    return await db.insert(
      'bookmarks',
      bookmark,
    );
  }

  // الحصول على جميع الإشارات
  Future<List<Map<String, dynamic>>> getAllBookmarks() async {
    final db = await database;
    return db.query(
      'bookmarks',
      orderBy: 'dateAdded DESC',
    );
  }

  // حذف إشارة
  Future<void> deleteBookmark(int id) async {
    final db = await database;
    await db.delete(
      'bookmarks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // إضافة إلى التاريخ
  Future<void> addToHistory(int surah, int ayah) async {
    final db = await database;
    await db.insert(
      'history',
      {
        'surah': surah,
        'ayah': ayah,
        'dateAccessed': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // الحصول على سجل التاريخ
  Future<List<Map<String, dynamic>>> getHistory() async {
    final db = await database;
    return db.query(
      'history',
      orderBy: 'dateAccessed DESC',
      limit: 50,
    );
  }

  // إضافة إلى المفضلة
  Future<int> addToFavorites(int surah, int ayah) async {
    final db = await database;
    return await db.insert(
      'favorites',
      {
        'surah': surah,
        'ayah': ayah,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // التحقق من المفضلة
  Future<bool> isFavorite(int surah, int ayah) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      where: 'surah = ? AND ayah = ?',
      whereArgs: [surah, ayah],
    );
    return maps.isNotEmpty;
  }

  // حذف من المفضلة
  Future<void> removeFromFavorites(int surah, int ayah) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'surah = ? AND ayah = ?',
      whereArgs: [surah, ayah],
    );
  }

  // الحصول على جميع المفضلات
  Future<List<Map<String, dynamic>>> getAllFavorites() async {
    final db = await database;
    return db.query('favorites');
  }

  // حفظ الإعداد
  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // الحصول على الإعداد
  Future<String?> getSetting(String key) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );

    if (maps.isNotEmpty) {
      return maps.first['value'];
    }
    return null;
  }

  // الحصول على جميع الإعدادات كـ Map
  Future<Map<String, int>> getSettings() async {
    final fontSize = await getSetting('font_size');
    final autoScrollSpeed = await getSetting('auto_scroll_speed');

    return {
      'font_size': int.tryParse(fontSize ?? '24') ?? 24,
      'auto_scroll_speed': int.tryParse(autoScrollSpeed ?? '5') ?? 5,
    };
  }

  // حفظ الإعدادات
  Future<void> saveSettings(int fontSize, int autoScrollSpeed) async {
    await saveSetting('font_size', fontSize.toString());
    await saveSetting('auto_scroll_speed', autoScrollSpeed.toString());
  }

  // الحصول على الإشارات (اسم متوافق)
  Future<List<Bookmark>> getBookmarks() async {
    final List<Map<String, dynamic>> maps = await getAllBookmarks();
    return List.generate(maps.length, (i) {
      return Bookmark(
        id: maps[i]['id'],
        surahNumber: maps[i]['surah'] ?? 0,
        ayahNumber: maps[i]['ayah'] ?? 0,
        surahName: maps[i]['title'] ?? '',
        timestamp: maps[i]['dateAdded'] ?? '',
      );
    });
  }

  // إضافة إشارة (اسم متوافق)
  Future<int> addBookmark(dynamic bookmark) async {
    if (bookmark is Map<String, dynamic>) {
      return insertBookmark(bookmark);
    } else {
      // إذا كان كائن نموذج (Model)
      return insertBookmark({
        'surah': bookmark.surahNumber,
        'ayah': bookmark.ayahNumber,
        'title': bookmark.surahName,
        'dateAdded': bookmark.timestamp,
      });
    }
  }
}
