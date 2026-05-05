import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'full_quran_screen.dart';
import '../data/quran_text.dart';
import '../core/constants/app_constants.dart';
import '../core/ui_widgets.dart';

class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredSurahs = [];
  List<Map<String, dynamic>> _filteredJuz = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _filteredSurahs = QuranText.allSurahs;
    _filteredJuz = QuranText.juzList;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    setState(() {
      if (query.isEmpty) {
        _filteredSurahs = QuranText.allSurahs;
        _filteredJuz = QuranText.juzList;
      } else {
        _filteredSurahs = QuranText.allSurahs.where((s) {
          final name = s['name'] as String;
          final number = s['number'].toString();
          return name.contains(query) || number.contains(query);
        }).toList();

        _filteredJuz = QuranText.juzList.where((j) {
          final name = j['surahName'] as String;
          final number = j['number'].toString();
          return name.contains(query) || number.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'فهرس القرآن الكريم',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              centerTitle: true,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Opacity(
                    opacity: 0.1,
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 150,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              Container(
                color: AppColors.primary,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.secondary,
                  indicatorWeight: 3,
                  labelColor: AppColors.secondary,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: const TextStyle(
                      fontFamily: 'Amiri',
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                  tabs: const [
                    Tab(text: 'السور'),
                    Tab(text: 'الأجزاء'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            // شريط البحث
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  color: isDark
                      ? AppColors.textDarkPrimary
                      : AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'ابحث عن سورة أو جزء...',
                  hintStyle: const TextStyle(fontFamily: 'Amiri'),
                  prefixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  suffixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.primary),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkBackground.withOpacity(0.5)
                      : Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onTap: () => setState(() => _isSearching = true),
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSurahList(isDark),
                  _buildJuzList(isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahList(bool isDark) {
    if (_filteredSurahs.isEmpty) return _buildEmptyState();

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _filteredSurahs.length,
        itemBuilder: (context, index) {
          final surah = _filteredSurahs[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildSurahTile(surah, isDark),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJuzList(bool isDark) {
    if (_filteredJuz.isEmpty) return _buildEmptyState();

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _filteredJuz.length,
        itemBuilder: (context, index) {
          final juz = _filteredJuz[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildJuzTile(juz, isDark),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSurahTile(Map<String, dynamic> surah, bool isDark) {
    final surahNumber = surah['number'] as int;
    final surahName = surah['name'] as String;
    final ayahsCount = surah['ayahCount'] as int;

    final List<int> madaniSurahs = [
      2, 3, 4, 5, 8, 9, 13, 22, 24, 33, 47, 48, 49, 55, 57, 58, 59, 60,
      61, 62, 63, 64, 65, 66, 76, 98, 99, 110
    ];
    final isMadani = madaniSurahs.contains(surahNumber);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                FullQuranScreen(surahNumber: surahNumber, initialAyah: 1),
          ),
        ),
        leading: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: AppColors.textMuted.withOpacity(0.5),
        ),
        title: Text(
          surahName,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
            fontFamily: 'Amiri',
          ),
        ),
        subtitle: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: (isMadani ? Colors.blue : AppColors.primary)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isMadani ? 'مدنية' : 'مكية',
                style: TextStyle(
                  fontSize: 11,
                  color: isMadani ? Colors.blue : AppColors.primary,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$ayahsCount آية',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                fontFamily: 'Amiri',
              ),
            ),
          ],
        ),
        trailing: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/icon/ayah_frame.png'),
              opacity: 0.2,
            ),
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$surahNumber',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJuzTile(Map<String, dynamic> juz, bool isDark) {
    final juzNumber = juz['number'] as int;
    final surahName = juz['surahName'] as String;
    final surahNumber = juz['surahNumber'] as int;
    final ayahNumber = juz['ayahNumber'] as int;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FullQuranScreen(
              surahNumber: surahNumber,
              initialAyah: ayahNumber,
            ),
          ),
        ),
        leading: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: AppColors.textMuted.withOpacity(0.5),
        ),
        title: Text(
          'الجزء $juzNumber',
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
            fontFamily: 'Amiri',
          ),
        ),
        subtitle: Text(
          'يبدأ من سورة $surahName',
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textMuted,
            fontFamily: 'Amiri',
          ),
        ),
        trailing: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.secondary, width: 1),
          ),
          child: Center(
            child: Icon(
              Icons.auto_stories_rounded,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'لم يتم العثور على نتائج',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textMuted,
              fontFamily: 'Amiri',
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._widget);

  final Widget _widget;

  @override
  double get minExtent => 48.0;
  @override
  double get maxExtent => 48.0;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return _widget;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
