import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database_helper.dart';
import '../models/quran_model.dart';
import '../data/tafsir_data.dart';
import '../data/quran_text.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';
import 'quran_index_screen.dart';
import '../core/constants/app_constants.dart';

class FullQuranScreen extends StatefulWidget {
  final int surahNumber;
  final int initialAyah;
  final bool startAutoScroll;
  final VoidCallback? toggleTheme;
  const FullQuranScreen({
    super.key,
    this.surahNumber = 1,
    this.initialAyah = 1,
    this.startAutoScroll = false,
    this.toggleTheme,
  });

  @override
  State<FullQuranScreen> createState() => _FullQuranScreenState();
}

class _FullQuranScreenState extends State<FullQuranScreen> {
  List<Map<String, dynamic>> _displayItems = [];
  List<Map<String, dynamic>> _ayahs = [];
  double _fontSize = 24;
  bool _isLoading = true;
  Map<String, bool> _bookmarks = {};
  String _surahName = '';
  late ScrollController _scrollController;
  final List<GlobalKey> _itemKeys = [];
  int _currentAyahNumber = 1;
  bool _showBars = true;
  Timer? _barHideTimer;

  bool _isAutoScrolling = false;
  int _scrollSpeed = 5;
  Timer? _scrollTimer;
  Timer? _nextSurahTimer;
  bool _isWaitingForNextSurah = false;
  Timer? _autoScrollDelayTimer;

  bool get _shouldShowOpeningBasmala {
    return widget.surahNumber != 9 && widget.surahNumber != 1;
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _currentAyahNumber = widget.initialAyah;
    _loadSettings();
    _loadQuran();
    _loadBookmarks();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = await DatabaseHelper().getSettings();
    setState(() {
      _fontSize =
          prefs.getDouble('fontSize') ?? settings['font_size']!.toDouble();
      _scrollSpeed = settings['auto_scroll_speed']!;
    });
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await DatabaseHelper().getBookmarks();
    setState(() {
      _bookmarks.clear();
      for (var b in bookmarks) {
        _bookmarks['${b.surahNumber}_${b.ayahNumber}'] = true;
      }
    });
  }

  void _resetBarVisibilityTimer() {
    _barHideTimer?.cancel();
    _barHideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _showBars = false);
      }
    });
  }

  void _toggleBars() {
    setState(() {
      _showBars = !_showBars;
    });
    if (_showBars) {
      _resetBarVisibilityTimer();
    } else {
      _barHideTimer?.cancel();
    }
  }

  int _getDisplayIndexByAyah(int ayahNumber) {
    for (var i = 0; i < _displayItems.length; i++) {
      final item = _displayItems[i];
      if (item['number'] == ayahNumber) {
        return i;
      }
    }
    return -1;
  }

  bool get _isCurrentAyahBookmarked {
    return _bookmarks['${widget.surahNumber}_$_currentAyahNumber'] == true;
  }

  void _setCurrentAyah(int ayahNumber) {
    setState(() {
      _currentAyahNumber = ayahNumber;
    });
    DatabaseHelper().saveProgress(widget.surahNumber, ayahNumber);
  }

  Future<void> _loadQuran() async {
    _ayahs = QuranText.getSurah(widget.surahNumber);
    final surahInfo = QuranText.allSurahs.firstWhere(
      (s) => s['number'] == widget.surahNumber,
      orElse: () => <String, dynamic>{'name': 'السورة ${widget.surahNumber}'},
    );
    _surahName = surahInfo['name'] as String;

    _displayItems.clear();
    _itemKeys.clear();
    if (_shouldShowOpeningBasmala) {
      _displayItems.add({
        'isBasmala': true,
        'text': 'بسم الله الرحمن الرحيم',
      });
      _itemKeys.add(GlobalKey());
    }
    for (var ayah in _ayahs) {
      _displayItems.add(ayah);
      _itemKeys.add(GlobalKey());
    }

    setState(() {
      _isLoading = false;
    });
    _resetBarVisibilityTimer();

    if (widget.initialAyah > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToAyah(widget.initialAyah);
      });
    }

    if (widget.startAutoScroll && _displayItems.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _autoScrollDelayTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) {
            if (_scrollController.hasClients) {
              _scrollController.jumpTo(0);
            }
            _startAutoScroll();
          }
        });
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoading && _displayItems.isNotEmpty && widget.initialAyah > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToAyah(widget.initialAyah);
      });
    }
  }

  Future<void> _scrollToAyah(int ayahNumber, {int retries = 15}) async {
    if (ayahNumber <= 0) return;
    final targetIndex = _getDisplayIndexByAyah(ayahNumber);
    if (targetIndex < 0) return;

    if (_itemKeys.length > targetIndex &&
        _itemKeys[targetIndex].currentContext != null &&
        _scrollController.hasClients) {
      await _scrollToExactItem(targetIndex);
      return;
    }

    if (_scrollController.hasClients) {
      double averageItemHeight = 200.0;
      final heights = <double>[];
      for (var i = 0; i < min(_itemKeys.length, 8); i++) {
        final itemContext = _itemKeys[i].currentContext;
        final itemSize = itemContext?.size;
        if (itemSize != null) {
          heights.add(itemSize.height);
        }
      }
      if (heights.isNotEmpty) {
        averageItemHeight =
            heights.reduce((value, element) => value + element) /
                    heights.length +
                8.0;
      }

      final viewportCenter = _scrollController.position.viewportDimension / 2;
      final estimatedOffset = (targetIndex * averageItemHeight - viewportCenter)
          .clamp(0.0, _scrollController.position.maxScrollExtent);
      _scrollController.jumpTo(estimatedOffset);
    }

    for (var attempt = 0; attempt < retries; attempt++) {
      if (_itemKeys.length > targetIndex &&
          _itemKeys[targetIndex].currentContext != null &&
          _scrollController.hasClients) {
        await _scrollToExactItem(targetIndex);
        return;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (_itemKeys.length > targetIndex &&
        _itemKeys[targetIndex].currentContext != null) {
      await Scrollable.ensureVisible(
        _itemKeys[targetIndex].currentContext!,
        duration: const Duration(milliseconds: 400),
        alignment: 0.0,
      );
    }
  }

  Future<void> _scrollToExactItem(int index) async {
    if (index < 0 || index >= _itemKeys.length) return;

    int waitCount = 0;
    while (waitCount < 15 &&
        (_itemKeys[index].currentContext == null ||
            !_scrollController.hasClients)) {
      await Future.delayed(const Duration(milliseconds: 100));
      waitCount++;
    }

    if (_itemKeys[index].currentContext != null &&
        _scrollController.hasClients) {
      try {
        final RenderBox renderBox =
            _itemKeys[index].currentContext!.findRenderObject() as RenderBox;
        final viewport = RenderAbstractViewport.of(renderBox);
        final revealOffset = viewport.getOffsetToReveal(renderBox, 0.0).offset;
        final targetOffset = revealOffset.clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );

        await _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );

        setState(() {
          final item = _displayItems[index];
          if (item['isBasmala'] != true) {
            _currentAyahNumber = item['number'] as int;
          }
        });
      } catch (e) {
        await Scrollable.ensureVisible(
          _itemKeys[index].currentContext!,
          duration: const Duration(milliseconds: 400),
          alignment: 0.0,
        );
      }
    }
  }

  void _startAutoScroll() {
    _autoScrollDelayTimer?.cancel();
    _autoScrollDelayTimer = null;

    if (_isAutoScrolling) {
      _stopAutoScroll();
      return;
    }
    if (_isWaitingForNextSurah) {
      _nextSurahTimer?.cancel();
      _isWaitingForNextSurah = false;
    }
    setState(() {
      _isAutoScrolling = true;
    });
    double step = 0.1 + (_scrollSpeed - 1) * (11.5 / 24);
    if (step < 0.5) step = 0.5;
    if (step > 12) step = 12;

    _scrollTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted || !_isAutoScrolling) {
        timer.cancel();
        return;
      }
      if (_scrollController.hasClients) {
        double newOffset = _scrollController.offset + step;
        double maxExtent = _scrollController.position.maxScrollExtent;
        if (newOffset >= maxExtent) {
          if (_isWaitingForNextSurah) return;
          _stopAutoScroll();
          _isWaitingForNextSurah = true;

          _nextSurahTimer = Timer(const Duration(seconds: 2), () {
            if (mounted) {
              _isWaitingForNextSurah = false;
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) _goToNextSurah();
              });
            }
          });
        } else {
          _scrollController.jumpTo(newOffset);
        }
      }
    });
  }

  void _stopAutoScroll() {
    _scrollTimer?.cancel();
    _nextSurahTimer?.cancel();
    _autoScrollDelayTimer?.cancel();
    _isWaitingForNextSurah = false;
    setState(() {
      _isAutoScrolling = false;
    });
  }

  Future<void> _goToNextSurah() async {
    _stopAutoScroll();
    final nextSurahNumber = widget.surahNumber + 1;
    if (nextSurahNumber <= 114) {
      final nextSurahAyahs = QuranText.getSurah(nextSurahNumber);
      if (nextSurahAyahs.isNotEmpty) {
        if (mounted) {
          await Future.delayed(const Duration(milliseconds: 300));
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => FullQuranScreen(
                  surahNumber: nextSurahNumber,
                  initialAyah: 1,
                  startAutoScroll: true,
                ),
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _toggleBookmark(int ayahNumber) async {
    final key = '${widget.surahNumber}_$ayahNumber';
    if (_bookmarks[key] == true) {
      final bookmarks = await DatabaseHelper().getBookmarks();
      final bookmark = bookmarks.firstWhere(
        (b) =>
            b.surahNumber == widget.surahNumber && b.ayahNumber == ayahNumber,
        orElse: () => throw Exception('Not found'),
      );
      await DatabaseHelper().deleteBookmark(bookmark.id);
      setState(() {
        _bookmarks[key] = false;
      });
    } else {
      final bookmark = Bookmark(
        id: 0,
        surahNumber: widget.surahNumber,
        ayahNumber: ayahNumber,
        surahName: _surahName,
        timestamp: DateTime.now().toString(),
      );
      await DatabaseHelper().addBookmark(bookmark);
      setState(() {
        _bookmarks[key] = true;
      });
    }
  }

  int _getCurrentJuz() {
    const Map<int, (int, int)> juzStarts = {
      1: (1, 1),
      2: (2, 142),
      3: (2, 253),
      4: (3, 93),
      5: (4, 24),
      6: (4, 148),
      7: (5, 82),
      8: (6, 111),
      9: (7, 88),
      10: (8, 41),
      11: (9, 93),
      12: (11, 6),
      13: (12, 53),
      14: (15, 1),
      15: (17, 1),
      16: (18, 75),
      17: (21, 1),
      18: (23, 1),
      19: (25, 21),
      20: (27, 56),
      21: (29, 46),
      22: (33, 31),
      23: (36, 28),
      24: (39, 32),
      25: (41, 47),
      26: (46, 1),
      27: (51, 31),
      28: (58, 1),
      29: (67, 1),
      30: (78, 1),
    };
    int currentJuz = 1;
    for (final entry in juzStarts.entries) {
      final (surah, ayah) = entry.value;
      if (widget.surahNumber > surah ||
          (widget.surahNumber == surah && _currentAyahNumber >= ayah)) {
        currentJuz = entry.key;
      } else {
        break;
      }
    }
    return currentJuz;
  }

  int _getCurrentPageNumber() {
    // خريطة تقريبية لبداية السور في صفحات مصحف المدينة (برواية ورش)
    // هذه القيم تعتمد على الطبعة المغربية أو طبعة المدينة لورش (604 صفحة)
    const Map<int, int> surahPageStarts = {
      1: 1, 2: 2, 3: 50, 4: 77, 5: 106, 6: 128, 7: 151, 8: 177, 9: 187,
      10: 208, 11: 221, 12: 235, 13: 249, 14: 255, 15: 262, 16: 267, 17: 282, 18: 293,
      19: 305, 20: 312, 21: 322, 22: 332, 23: 342, 24: 350, 25: 359, 26: 367, 27: 377,
      28: 385, 29: 396, 30: 404, 31: 411, 32: 415, 33: 418, 34: 428, 35: 434, 36: 440,
      37: 446, 38: 453, 39: 458, 40: 467, 41: 477, 42: 483, 43: 489, 44: 496, 45: 499,
      46: 502, 47: 507, 48: 511, 49: 515, 50: 518, 51: 520, 52: 523, 53: 526, 54: 528,
      55: 531, 56: 534, 57: 537, 58: 542, 59: 545, 60: 549, 61: 551, 62: 553, 63: 554,
      64: 556, 65: 558, 66: 560, 67: 562, 68: 564, 69: 566, 70: 568, 71: 570, 72: 572,
      73: 574, 74: 575, 75: 577, 76: 578, 77: 580, 78: 582, 79: 583, 80: 585, 81: 586,
      82: 587, 83: 587, 84: 589, 85: 590, 86: 591, 87: 591, 88: 592, 89: 593, 90: 594,
      91: 91, 92: 595, 93: 596, 94: 596, 95: 597, 96: 597, 97: 598, 98: 598, 99: 599,
      100: 599, 101: 600, 102: 600, 103: 601, 104: 601, 105: 601, 106: 602, 107: 602,
      108: 602, 109: 603, 110: 603, 111: 603, 112: 604, 113: 604, 114: 604
    };

    int startPage = surahPageStarts[widget.surahNumber] ?? 1;
    final currentIndex = _getDisplayIndexByAyah(_currentAyahNumber);
    
    // تقدير لعدد الآيات في الصفحة (تقريباً 15 سطراً، كل سطر قد يحتوي آية أو جزء منها)
    // سنستخدم معدل 12 عنصر عرض لكل صفحة كتقدير
    int pageOffset = currentIndex ~/ 12;
    
    return startPage + pageOffset;
  }

  void _openBookmarks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookmarksScreen()),
    );
  }

  Future<void> _toggleCurrentBookmark() async {
    await _toggleBookmark(_currentAyahNumber);
  }

  Widget _buildEndOfSurahCard() {
    final nextSurahNumber = widget.surahNumber + 1;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Card(
        color: const Color(0xFF1E5631),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'نهاية السورة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'لقد وصلت إلى نهاية سورة $_surahName. يمكنك الانتقال إلى السورة التالية أو مراجعة التفسير.',
                style: const TextStyle(color: Colors.white70, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (nextSurahNumber <= 114)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FullQuranScreen(
                          surahNumber: nextSurahNumber,
                          initialAyah: 1,
                          startAutoScroll: false,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.navigate_next),
                  label: const Text('السورة التالية'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      offset: _showBars ? Offset.zero : const Offset(0, 1.2),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primaryDark.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(color: AppColors.secondary.withOpacity(0.2), width: 1),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  _isAutoScrolling ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  color: AppColors.secondary,
                  size: 36,
                ),
                onPressed: _startAutoScroll,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _surahName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'صفحة ${_getCurrentPageNumber()}',
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'الجزء ${_getCurrentJuz()}',
                          style: const TextStyle(color: AppColors.secondary, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShowBarsButton() {
    return Positioned(
      bottom: 18,
      right: 18,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _showBars ? 0 : 1,
        child: FloatingActionButton(
          mini: true,
          onPressed: _toggleBars,
          backgroundColor: const Color(0xFF1E5631),
          child: const Icon(Icons.visibility),
        ),
      ),
    );
  }

  Widget _buildAppInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFE8F5E9), Color(0xFFD7EDDA)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Icon(Icons.info_outline, color: Color(0xFF2E7D32), size: 28),
                  Expanded(
                    child: Text(
                      'لمحة عن التطبيق',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                "هذا التطبيق 'بطاقة المصحف' صدقة جارية عن المرحوم إسلام سعدان، نسأل الله تعالى أن يبوئه جنة الفردوس الأعلى.",
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: 15, height: 1.7, color: Color(0xFF1B5E20)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          toggleTheme: widget.toggleTheme ?? () {},
        ),
      ),
    );
  }

  void _showTafsir(int ayahNumber, String ayahText) {
    final tafsir = TafsirData.getTafsir(widget.surahNumber, ayahNumber);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.book, color: Color(0xFFD4AF37)),
                SizedBox(width: 8),
                Text('التفسير الميسر',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E5631).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                ayahText,
                style: const TextStyle(fontSize: 18, fontFamily: 'Amiri'),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tafsir,
              style: TextStyle(
                fontSize: 16, 
                height: 1.5,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.white.withOpacity(0.9) 
                    : Colors.black87,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E5631),
                  foregroundColor: Colors.white),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_displayItems.isEmpty && !_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('سورة $_surahName'), centerTitle: true),
        body: const Center(child: Text('هذه السورة غير متوفرة حالياً')),
      );
    }

    return Scaffold(
      appBar: _showBars
          ? AppBar(
              centerTitle: true,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.dashboard_rounded, color: AppColors.secondary),
                  tooltip: 'الواجهة الرئيسية',
                  onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                ),
                IconButton(
                  icon: const Icon(Icons.list_alt_rounded, color: Colors.white),
                  tooltip: 'الفهرس',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const QuranIndexScreen()),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.bookmarks, color: Colors.white),
                  tooltip: 'فتح بطاقة الإشارات المرجعية',
                  onPressed: _openBookmarks,
                ),
                IconButton(
                  icon: Icon(
                    _isCurrentAyahBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: Colors.white,
                  ),
                  tooltip: _isCurrentAyahBookmarked
                      ? 'إزالة الإشارة من الآية الحالية'
                      : 'وضع إشارة على الآية الحالية',
                  onPressed: _toggleCurrentBookmark,
                ),
                IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white),
                  tooltip: 'الإعدادات',
                  onPressed: _showSettings,
                ),
                IconButton(
                  icon: Icon(_isAutoScrolling ? Icons.stop : Icons.play_arrow,
                      color: Colors.white, size: 26),
                  onPressed: () {
                    _startAutoScroll();
                    _resetBarVisibilityTimer();
                  },
                  tooltip: _isAutoScrolling
                      ? 'إيقاف التمرير'
                      : 'بدء التمرير التلقائي',
                ),
              ],
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GestureDetector(
              onTap: _toggleBars,
              child: Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                          itemCount: _displayItems.length + 1,
                          cacheExtent: 1500, // تحسين سرعة التمرير عبر تحميل مسبق
                          addRepaintBoundaries: true,
                          itemBuilder: (context, index) {
                            if (index == _displayItems.length) {
                              return _buildEndOfSurahCard();
                            }

                            final item = _displayItems[index];
                            final isBasmala = item['isBasmala'] == true;

                            if (isBasmala) {
                              return Container(
                                key: _itemKeys[index],
                                margin: const EdgeInsets.only(bottom: 16),
                                child: Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 20, horizontal: 16),
                                    child: Center(
                                      child: Text(
                                        item['text'] as String,
                                        textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: _fontSize + 4,
                                            fontFamily: 'Amiri',
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).brightness == Brightness.dark
                                                ? AppColors.secondary
                                                : AppColors.primary,
                                          ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }

                            final ayahNumber = item['number'] as int;
                            final ayahText = item['text'] as String;
                            final isBookmarked = _bookmarks[
                                    '${widget.surahNumber}_$ayahNumber'] ??
                                false;

                            return GestureDetector(
                              onTap: () => _setCurrentAyah(ayahNumber),
                              child: Container(
                                key: _itemKeys[index],
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  elevation: 2,
                                  color: Theme.of(context).cardColor,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                IconButton(
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  icon: Icon(
                                                    isBookmarked
                                                        ? Icons.bookmark
                                                        : Icons.bookmark_border,
                                                    color: isBookmarked
                                                        ? const Color(
                                                            0xFFD4AF37)
                                                        : Colors.grey,
                                                    size: 22,
                                                  ),
                                                  onPressed: () =>
                                                      _toggleBookmark(
                                                          ayahNumber),
                                                ),
                                                const SizedBox(width: 6),
                                                IconButton(
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  icon: const Icon(
                                                    Icons.info_outline,
                                                    size: 22,
                                                  ),
                                                  onPressed: () => _showTafsir(
                                                      ayahNumber, ayahText),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF1E5631),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '$ayahNumber',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          ayahText,
                                          textDirection: TextDirection
                                              .rtl, // <-- الحل للفراغ على اليمين
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: _fontSize,
                                            height: 2.0,
                                            fontFamily: 'Amiri',
                                            fontWeight: FontWeight.w500,
                                            color: Theme.of(context).brightness == Brightness.dark
                                                ? AppColors.textDarkPrimary.withOpacity(0.9)
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _buildBottomBar(),
                  ),
                  if (!_showBars) _buildShowBarsButton(),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _nextSurahTimer?.cancel();
    _autoScrollDelayTimer?.cancel();
    DatabaseHelper().saveProgress(widget.surahNumber, _currentAyahNumber);
    _scrollController.dispose();
    super.dispose();
  }
}
