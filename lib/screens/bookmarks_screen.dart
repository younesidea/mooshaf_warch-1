import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/database_helper.dart';
import '../models/quran_model.dart';
import 'full_quran_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<Bookmark> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await DatabaseHelper().getBookmarks();
    if (!mounted) return;
    setState(() {
      _bookmarks = bookmarks;
      _isLoading = false;
    });
  }

  Future<void> _deleteBookmark(int id) async {
    final messenger = ScaffoldMessenger.of(context);
    await DatabaseHelper().deleteBookmark(id);
    if (!mounted) return;
    await _loadBookmarks();
    messenger.showSnackBar(const SnackBar(content: Text('تم حذف الإشارة')));
  }

  void _navigateToBookmark(Bookmark bookmark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullQuranScreen(
          surahNumber: bookmark.surahNumber,
          initialAyah: bookmark.ayahNumber,
        ),
      ),
    );
  }

  Widget _buildAppOverviewCard() {
    return Card(
      elevation: AppDimens.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.borderRadiusL),
      ),
      color: AppColors.primary.withOpacity(0.12),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: const [
            Text(
              'لمحة عن التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'هذا التطبيق يساعدك على حفظ مكان القراءة واستعراض الآيات مع التفسير وسهولة الوصول إلى الإشارات المرجعية.',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 14, color: AppColors.primaryDark),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإشارات المرجعية')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildAppOverviewCard(),
                Expanded(
                  child: _bookmarks.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.bookmark_border,
                                  size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('لا توجد إشارات',
                                  style: TextStyle(fontSize: 18)),
                              SizedBox(height: 8),
                              Text('أضف إشارة من شاشة المصحف',
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _bookmarks.length,
                          itemBuilder: (context, index) {
                            final b = _bookmarks[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF1E5631),
                                  child: Text(
                                      '${b.surahNumber}:${b.ayahNumber}',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 12)),
                                ),
                                title: Text(b.surahName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                    'الآية ${b.ayahNumber} | ${b.timestamp.substring(0, 10)}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () => _deleteBookmark(b.id),
                                ),
                                onTap: () => _navigateToBookmark(b),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
