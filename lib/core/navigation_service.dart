import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;

  NavigationService._internal();

  // مدير التنقل
  late final GoRouter _router;

  // تهيئة مدير التنقل
  void initializeRouter(BuildContext context) {
    _router = GoRouter(
      routes: [
        // الشاشة الرئيسية
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
          routes: [
            // شاشة القراءة
            GoRoute(
              path: 'read',
              builder: (context, state) => const QuranReaderScreen(),
            ),

            // شاشة البحث
            GoRoute(
              path: 'search',
              builder: (context, state) => const SearchScreen(),
            ),

            // شاشة الإشارات
            GoRoute(
              path: 'bookmarks',
              builder: (context, state) => const BookmarksScreen(),
            ),

            // شاشة المفضلة
            GoRoute(
              path: 'favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),

            // شاشة الإعدادات
            GoRoute(
              path: 'settings',
              builder: (context, state) => const SettingsScreen(),
            ),

            // شاشة السورة
            GoRoute(
              path: 'surah/:surahNumber',
              builder: (context, state) => SurahScreen(
                surahNumber: int.parse(state.pathParameters['surahNumber']!),
              ),
            ),

            // شاشة الآية
            GoRoute(
              path: 'ayah/:surahNumber/:ayahNumber',
              builder: (context, state) => AyahScreen(
                surahNumber: int.parse(state.pathParameters['surahNumber']!),
                ayahNumber: int.parse(state.pathParameters['ayahNumber']!),
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => ErrorScreen(
        error: state.error,
      ),
      // إعداد التنقل السفلي
      navigatorKey: GlobalKey<NavigatorState>(),
    );
  }

  // الحصول على مدير التنقل
  GoRouter get router => _router;

  // التنقل إلى شاشة محددة
  void navigateTo(String path) {
    _router.go(path);
  }

  // التنقل إلى شاشة محددة مع استبدال المسار الحالي
  void replaceTo(String path) {
    _router.replace(path);
  }

  // العودة إلى الشاشة السابقة
  void goBack() {
    _router.pop();
  }

  // التنقل إلى الشاشة الرئيسية
  void navigateToHome() {
    _router.go('/');
  }

  // التنقل إلى شاشة القراءة
  void navigateToReader() {
    _router.go('/read');
  }

  // التنقل إلى شاشة البحث
  void navigateToSearch() {
    _router.go('/search');
  }

  // التنقل إلى شاشة الإشارات
  void navigateToBookmarks() {
    _router.go('/bookmarks');
  }

  // التنقل إلى شاشة المفضلة
  void navigateToFavorites() {
    _router.go('/favorites');
  }

  // التنقل إلى شاشة الإعدادات
  void navigateToSettings() {
    _router.go('/settings');
  }

  // التنقل إلى شاشة سورة معينة
  void navigateToSurah(int surahNumber) {
    _router.go('/surah/$surahNumber');
  }

  // التنقل إلى شاشة آية معينة
  void navigateToAyah(int surahNumber, int ayahNumber) {
    _router.go('/ayah/$surahNumber/$ayahNumber');
  }
}

// الشاشات الرئيسية (مثال)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      body: const Center(child: Text('شاشة رئيسية')),
    );
  }
}

class QuranReaderScreen extends StatelessWidget {
  const QuranReaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('القرآن')),
      body: const Center(child: Text('شاشة القرآن')),
    );
  }
}

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: const Center(child: Text('شاشة البحث')),
    );
  }
}

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإشارات')),
      body: const Center(child: Text('شاشة الإشارات')),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: const Center(child: Text('شاشة المفضلة')),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: const Center(child: Text('شاشة الإعدادات')),
    );
  }
}

class SurahScreen extends StatelessWidget {
  final int surahNumber;

  const SurahScreen({super.key, required this.surahNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورة $surahNumber')),
      body: Center(child: Text('شاشة سورة $surahNumber')),
    );
  }
}

class AyahScreen extends StatelessWidget {
  final int surahNumber;
  final int ayahNumber;

  const AyahScreen({super.key, required this.surahNumber, required this.ayahNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('آية $ayahNumber من سورة $surahNumber')),
      body: Center(child: Text('شاشة آية $ayahNumber من سورة $surahNumber')),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خطأ')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('حدث خطأ'),
            if (error != null) Text(error.toString()),
          ],
        ),
      ),
    );
  }
}
