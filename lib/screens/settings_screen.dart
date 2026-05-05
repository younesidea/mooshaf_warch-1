import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database_helper.dart';
import '../core/constants/app_constants.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? toggleTheme;
  const SettingsScreen({super.key, this.toggleTheme});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _fontSize = 24;
  int _autoScrollSpeed = 5;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = await DatabaseHelper().getSettings();
    setState(() {
      _fontSize =
          prefs.getDouble('fontSize') ?? settings['font_size']!.toDouble();
      _autoScrollSpeed = settings['auto_scroll_speed']!;
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _saveFontSize(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', value);
    await DatabaseHelper().saveSettings(value.toInt(), _autoScrollSpeed);
    setState(() {
      _fontSize = value;
    });
  }

  Future<void> _saveAutoScrollSpeed(int value) async {
    await DatabaseHelper().saveSettings(_fontSize.toInt(), value);
    setState(() {
      _autoScrollSpeed = value;
    });
    // تم حذف إشعار SnackBar
  }

  Widget _buildAppOverviewCard() {
    return Card(
      elevation: AppDimens.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.borderRadiusL),
      ),
      color: AppColors.secondary.withOpacity(0.12),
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
                  color: AppColors.secondaryDark),
            ),
            SizedBox(height: 8),
            Text(
              'يمكنك تعديل حجم الخط وسرعة التمرير التلقائي، بالإضافة إلى تفعيل الوضع المظلم ووضع الإشارات المرجعية بسهولة.',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAppOverviewCard(),
          Card(
            child: SwitchListTile(
              title: const Text('الوضع المظلم'),
              secondary: const Icon(Icons.dark_mode),
              value: _isDarkMode,
              onChanged: (value) {
                setState(() => _isDarkMode = value);
                widget.toggleTheme?.call();
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('حجم الخط',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.text_decrease),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 16,
                          max: 40,
                          divisions: 24,
                          label: '${_fontSize.toInt()}',
                          onChanged: (value) {
                            setState(() => _fontSize = value);
                            _saveFontSize(value);
                          },
                        ),
                      ),
                      const Icon(Icons.text_increase),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'القيمة الحالية: ${_fontSize.toInt()} نقطة',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      style: TextStyle(
                          fontSize: _fontSize, fontFamily: AppTextStyles.amiri),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('سرعة التمرير التلقائي',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.slow_motion_video),
                      Expanded(
                        child: Slider(
                          value: _autoScrollSpeed.toDouble(),
                          min: 1,
                          max: 25,
                          divisions: 24,
                          label: '$_autoScrollSpeed',
                          onChanged: (value) {
                            setState(() => _autoScrollSpeed = value.toInt());
                            _saveAutoScrollSpeed(_autoScrollSpeed);
                          },
                        ),
                      ),
                      const Icon(Icons.fast_forward),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'السرعة الحالية: $_autoScrollSpeed (1 أبطأ، 25 أسرع)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'القيم الأكبر تزيد سرعة التمرير، والقيم الأصغر تبطئه.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: const AboutListTile(
              applicationName: 'قرآن ورش',
              applicationVersion: '2.0.0',
              applicationIcon: Icon(Icons.menu_book, color: AppColors.primary),
              aboutBoxChildren: [
                SizedBox(height: 16),
                Text('تطبيق القرآن الكريم برواية ورش عن نافع'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
