import 'package:flutter/material.dart';
import 'full_quran_screen.dart';
import '../data/quran_text.dart';

class IndexDetailsScreen extends StatefulWidget {
  const IndexDetailsScreen({super.key});

  @override
  State<IndexDetailsScreen> createState() => _IndexDetailsScreenState();
}

class _IndexDetailsScreenState extends State<IndexDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // تحديد بداية كل جزء
  (int surah, int ayah) _getStartOfJuz(int juzNumber) {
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
    return juzStarts[juzNumber] ?? (1, 1);
  }

  (int surah, int ayah) _getStartOfHizb(int hizbNumber) {
    int juzNumber = ((hizbNumber - 1) ~/ 2) + 1;
    return _getStartOfJuz(juzNumber);
  }

  String _getSurahName(int surahNumber) {
    final surah = QuranText.allSurahs.firstWhere(
      (s) => s['number'] == surahNumber,
      orElse: () => <String, dynamic>{'name': 'الفاتحة'},
    );
    return surah['name'] as String;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرس الأجزاء والأحزاب'),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'الأجزاء', icon: Icon(Icons.format_list_numbered)),
            Tab(text: 'الأحزاب', icon: Icon(Icons.bookmark)),
          ],
          labelColor: Color(0xFFD4AF37),
          unselectedLabelColor: Colors.white70,
          indicatorColor: Color(0xFFD4AF37),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildJuzList(),
          _buildHizbList(),
        ],
      ),
    );
  }

  Widget _buildJuzList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 30,
      itemBuilder: (context, index) {
        final juzNumber = index + 1;
        final (surah, ayah) = _getStartOfJuz(juzNumber);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1E5631),
              child: Text('$juzNumber',
                  style: const TextStyle(color: Colors.white)),
            ),
            title: Text('الجزء $juzNumber',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('يبدأ من سورة ${_getSurahName(surah)} الآية $ayah'),
            trailing:
                const Icon(Icons.arrow_forward_ios, color: Color(0xFF1E5631)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FullQuranScreen(surahNumber: surah, initialAyah: ayah),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHizbList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 60,
      itemBuilder: (context, index) {
        final hizbNumber = index + 1;
        final (surah, ayah) = _getStartOfHizb(hizbNumber);
        final juzNumber = ((hizbNumber - 1) ~/ 2) + 1;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1E5631).withOpacity(0.8),
              child: Text('$hizbNumber',
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
            title: Text('الحزب $hizbNumber',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
                'الجزء $juzNumber | يبدأ من سورة ${_getSurahName(surah)} الآية $ayah'),
            trailing:
                const Icon(Icons.arrow_forward_ios, color: Color(0xFF1E5631)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FullQuranScreen(surahNumber: surah, initialAyah: ayah),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
