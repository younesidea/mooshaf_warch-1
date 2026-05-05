import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'core/app_provider.dart';
import 'core/navigation_service.dart';
import 'core/database_helper.dart';
import 'core/audio_service.dart';
import 'core/translation_service.dart';
import 'core/tafsir_service.dart';
import 'core/search_service.dart';
import 'core/network_service.dart';
import 'screens/splash_screen.dart';
import 'data/quran_text.dart';

void main() async {
  // التأكد من أن widgets_BINDING تم تهيئتها
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة قاعدة البيانات
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final dbHelper = DatabaseHelper();
  await dbHelper.database;

  // تهيئة خدمة الصوت
  final audioService = AudioService();
  await audioService.initialize();

  // تهيئة خدمة الترجمة
  final translationService = TranslationService();
  await translationService.preloadTranslations();

  // تحميل بيانات القرآن
  await QuranText.loadQuran();

  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider()..loadData(),
      child: const QuranApp(),
    ),
  );
}

class QuranApp extends StatefulWidget {
  const QuranApp({super.key});

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> {
  @override
  void initState() {
    super.initState();
    // سيتم تهيئة الثيم عبر AppProvider تلقائياً عند تحميل البيانات
  }

  void toggleTheme() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    await appProvider.setDarkMode(!appProvider.isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return MaterialApp(
      title: 'موسوارش',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(appProvider.isDarkMode),
      darkTheme: AppTheme.darkTheme,
      themeMode: appProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('ar', 'SA'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'SA')],
      home: SplashScreen(toggleTheme: toggleTheme),
    );
  }
}

