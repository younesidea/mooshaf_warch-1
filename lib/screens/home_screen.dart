import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'full_quran_screen.dart' as quran;
import 'quran_index_screen.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';
import 'azkar_screen.dart';
import '../core/database_helper.dart';
import '../models/quran_model.dart';
import '../data/quran_text.dart';
import '../core/constants/app_constants.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const HomeScreen({super.key, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  ReadingProgress? _lastProgress;
  bool _isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadLastReading();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadLastReading() async {
    final progress = await DatabaseHelper().getProgress();
    if (mounted) {
      setState(() {
        _lastProgress = progress;
        _isLoading = false;
      });
    }
  }

  void _continueReading() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => _lastProgress != null
            ? quran.FullQuranScreen(
                surahNumber: _lastProgress!.surahNumber,
                initialAyah: _lastProgress!.ayahNumber,
                toggleTheme: widget.toggleTheme,
              )
            : quran.FullQuranScreen(
                surahNumber: 1,
                toggleTheme: widget.toggleTheme,
              ),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    ).then((_) => _loadLastReading());
  }

  String _getSurahName(int surahNumber) {
    return QuranText.getSurahName(surahNumber);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.background,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(isDark),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AnimationLimiter(
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: const Duration(milliseconds: 500),
                          childAnimationBuilder: (widget) => SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(child: widget),
                          ),
                          children: [
                            const SizedBox(height: 24),
                            _buildLastReadingCard(isDark),
                            const SizedBox(height: 32),
                            _buildSectionHeader('اكتشف المصحف', isDark),
                            const SizedBox(height: 16),
                            _buildMenuGrid(isDark),
                            const SizedBox(height: 32),
                            _buildSectionHeader('إحصائيات القراءة', isDark),
                            const SizedBox(height: 16),
                            _buildStatsCard(isDark),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 180,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primary,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: const Text(
          'مصحف ورش',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            ),
            Positioned(
              top: -20,
              left: -20,
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.star_rounded, size: 150, color: Colors.white),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 12), // فراغ بين البسملة والرواية
                  Text(
                    'برواية ورش عن نافع',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: Colors.white,
          ),
          onPressed: widget.toggleTheme,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Amiri',
            color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  Widget _buildLastReadingCard(bool isDark) {
    if (_isLoading) {
      return Shimmer.fromColors(
        baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        highlightColor: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _continueReading,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E5631), Color(0xFF2E8B57)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: -10,
              top: -10,
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.auto_stories, size: 100, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'متابعة القراءة',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _lastProgress != null
                              ? 'سورة ${_getSurahName(_lastProgress!.surahNumber)} • الآية ${_lastProgress!.ayahNumber}'
                              : 'ابدأ قراءة القرآن الكريم',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGrid(bool isDark) {
    final List<_MenuData> menus = [
      _MenuData('فهرس السور', Icons.list_alt_rounded, const Color(0xFF2196F3),
          () => _navigateTo(const QuranIndexScreen())),
      _MenuData('العلامات', Icons.bookmark_rounded, const Color(0xFFFF9800),
          () => _navigateTo(const BookmarksScreen())),
      _MenuData('الأذكار', Icons.auto_stories_rounded, const Color(0xFF9C27B0),
          () => _navigateTo(const AzkarScreen())),
      _MenuData('الإعدادات', Icons.settings_rounded, const Color(0xFF607D8B),
          () => _navigateTo(SettingsScreen(toggleTheme: widget.toggleTheme))),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: menus.length,
      itemBuilder: (context, index) {
        final menu = menus[index];
        return GestureDetector(
          onTap: menu.onTap,
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: menu.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(menu.icon, color: menu.color, size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  menu.title,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('١١٤', 'سورة', Icons.book_rounded, isDark),
          _buildStatItem('٦٢٣٦', 'آية', Icons.format_list_numbered, isDark),
          _buildStatItem('٣٠', 'جزء', Icons.auto_stories_rounded, isDark),
        ],
      ),
    );
  }

  Widget _buildStatItem(String val, String label, IconData icon, bool isDark) {
    return Column(
      children: [
        Icon(icon, color: AppColors.secondary, size: 20),
        const SizedBox(height: 8),
        Text(
          val,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  void _navigateTo(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) => _loadLastReading());
  }
}

class _MenuData {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _MenuData(this.title, this.icon, this.color, this.onTap);
}
