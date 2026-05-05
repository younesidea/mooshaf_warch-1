import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_settings.dart';
import 'database_helper.dart';

// نموذج بيانات القرآن
class QuranAyah {
  final int id;
  final int surah;
  final int ayah;
  final String text;
  final String tafsir;
  final int page;
  final int juz;
  final int hizbQuarter;
  final bool sajda;
  final int ruku;
  final int manzil;
  final int nuzul;

  QuranAyah({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.text,
    required this.tafsir,
    required this.page,
    required this.juz,
    required this.hizbQuarter,
    required this.sajda,
    required this.ruku,
    required this.manzil,
    required this.nuzul,
  });
}

// مدير حالة التطبيق
class AppProvider extends ChangeNotifier {
  // حالة التطبيق
  bool _isDarkMode = false;
  double _fontSize = 16.0;
  bool _audioEnabled = true;
  bool _isLoading = false;
  String _currentReciter = 'default';
  String _currentTranslation = 'none';

  // البيانات
  List<QuranAyah> _quranData = [];
  List<Map<String, dynamic>> _bookmarks = [];
  List<Map<String, dynamic>> _favorites = [];
  List<Map<String, dynamic>> _history = [];

  // الحصول على القيم
  bool get isDarkMode => _isDarkMode;
  double get fontSize => _fontSize;
  bool get audioEnabled => _audioEnabled;
  bool get isLoading => _isLoading;
  String get currentReciter => _currentReciter;
  String get currentTranslation => _currentTranslation;

  List<QuranAyah> get quranData => _quranData;
  List<Map<String, dynamic>> get bookmarks => _bookmarks;
  List<Map<String, dynamic>> get favorites => _favorites;
  List<Map<String, dynamic>> get history => _history;

  // تعيين القيم وتحديث الإعدادات
  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await AppSettings.setNightMode(value);
    notifyListeners();
  }

  Future<void> setFontSize(double value) async {
    _fontSize = value;
    await AppSettings.setFontSize(value);
    notifyListeners();
  }

  Future<void> setAudioEnabled(bool value) async {
    _audioEnabled = value;
    await AppSettings.setAudioEnabled(value);
    notifyListeners();
  }

  Future<void> setCurrentReciter(String value) async {
    _currentReciter = value;
    await AppSettings.setReciter(value);
    notifyListeners();
  }

  Future<void> setCurrentTranslation(String value) async {
    _currentTranslation = value;
    await AppSettings.setTranslation(value);
    notifyListeners();
  }

  // تحميل البيانات من قاعدة البيانات
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // تحميل الإعدادات
      _isDarkMode = await AppSettings.getNightMode() ?? false;
      _fontSize = await AppSettings.getFontSize() ?? 16.0;
      _audioEnabled = await AppSettings.getAudioEnabled() ?? true;
      _currentReciter = await AppSettings.getReciter() ?? 'default';
      _currentTranslation = await AppSettings.getTranslation() ?? 'none';

      // تحميل البيانات
      final dbHelper = DatabaseHelper();
      _bookmarks = await dbHelper.getAllBookmarks();
      _favorites = await dbHelper.getAllFavorites();
      _history = await dbHelper.getHistory();

      // تحميل بيانات القرآن (يمكن تحميلها من ملف JSON)
      // _quranData = await loadQuranData();

      notifyListeners();
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إضافة إشارة
  Future<void> addBookmark(Map<String, dynamic> bookmark) async {
    final dbHelper = DatabaseHelper();
    await dbHelper.insertBookmark(bookmark);
    _bookmarks = await dbHelper.getAllBookmarks();
    notifyListeners();
  }

  // حذف إشارة
  Future<void> removeBookmark(int id) async {
    final dbHelper = DatabaseHelper();
    await dbHelper.deleteBookmark(id);
    _bookmarks = await dbHelper.getAllBookmarks();
    notifyListeners();
  }

  // التحقق من المفضلة
  Future<bool> checkFavorite(int surah, int ayah) async {
    final dbHelper = DatabaseHelper();
    return await dbHelper.isFavorite(surah, ayah);
  }

  // إضافة إلى المفضلة
  Future<void> addToFavorites(int surah, int ayah) async {
    final dbHelper = DatabaseHelper();
    await dbHelper.addToFavorites(surah, ayah);
    _favorites = await dbHelper.getAllFavorites();
    notifyListeners();
  }

  // حذف من المفضلة
  Future<void> removeFromFavorites(int surah, int ayah) async {
    final dbHelper = DatabaseHelper();
    await dbHelper.removeFromFavorites(surah, ayah);
    _favorites = await dbHelper.getAllFavorites();
    notifyListeners();
  }

  // إضافة إلى التاريخ
  Future<void> addToHistory(int surah, int ayah) async {
    final dbHelper = DatabaseHelper();
    await dbHelper.addToHistory(surah, ayah);
    _history = await dbHelper.getHistory();
    notifyListeners();
  }
}

// مدير التطبيق
class AppManager {
  static void initializeApp(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.loadData();
  }
}
