import 'package:flutter/material.dart';

class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  final List<Map<String, dynamic>> _azkar = [
    {
      'title': 'دعاء الصباح',
      'text': 'اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور',
      'count': 1,
    },
    {
      'title': 'دعاء المساء',
      'text': 'اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير',
      'count': 1,
    },
    {
      'title': 'سبحان الله وبحمده',
      'text': 'سبحان الله وبحمده',
      'count': 100,
    },
    {
      'title': 'أستغفر الله',
      'text': 'أستغفر الله العظيم الذي لا إله إلا هو الحي القيوم وأتوب إليه',
      'count': 100,
    },
    {
      'title': 'لا إله إلا الله',
      'text': 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',
      'count': 100,
    },
    {
      'title': 'دعاء النوم',
      'text': 'اللهم باسمك أموت وأحيا',
      'count': 1,
    },
    {
      'title': 'دعاء الاستيقاظ',
      'text': 'الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور',
      'count': 1,
    },
    {
      'title': 'دعاء دخول المسجد',
      'text': 'اللهم افتح لي أبواب رحمتك',
      'count': 1,
    },
    {
      'title': 'دعاء الخروج من المسجد',
      'text': 'اللهم إني أسألك من فضلك',
      'count': 1,
    },
    {
      'title': 'دعاء الطعام',
      'text': 'اللهم بارك لنا فيما رزقتنا وقنا عذاب النار',
      'count': 1,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأذكار'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _azkar.length,
        itemBuilder: (context, index) {
          final zikr = _azkar[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF1E5631),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
              title: Text(
                zikr['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text('العدد: ${zikr['count']}'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          zikr['text'] as String,
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.6,
                            fontFamily: 'Amiri',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          int counter = 0; // تعريف العداد خارج الـ builder ليحتفظ بقيمته
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              backgroundColor: Theme.of(context).cardColor,
                              title: const Text(
                                'مسبحة الأذكار',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Color(0xFF1E5631), fontWeight: FontWeight.bold),
                              ),
                              content: StatefulBuilder(
                                builder: (context, setStateDialog) {
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        zikr['text'] as String,
                                        style: const TextStyle(fontSize: 18, fontFamily: 'Amiri', height: 1.5),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 30),
                                      GestureDetector(
                                        onTap: () {
                                          setStateDialog(() {
                                            if (counter < (zikr['count'] as int)) {
                                              counter++;
                                            }
                                            if (counter == (zikr['count'] as int)) {
                                              Future.delayed(const Duration(milliseconds: 300), () {
                                                if (context.mounted) {
                                                  Navigator.pop(context);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: const Text('تم إكمال الذكر، تقبل الله منك'),
                                                      backgroundColor: const Color(0xFF1E5631),
                                                      behavior: SnackBarBehavior.floating,
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                    ),
                                                  );
                                                }
                                              });
                                            }
                                          });
                                        },
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            SizedBox(
                                              width: 140,
                                              height: 140,
                                              child: CircularProgressIndicator(
                                                value: counter / (zikr['count'] as int),
                                                strokeWidth: 8,
                                                backgroundColor: Colors.grey.withOpacity(0.2),
                                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                                              ),
                                            ),
                                            Container(
                                              width: 120,
                                              height: 120,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF1E5631),
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.3),
                                                    blurRadius: 10,
                                                    spreadRadius: 2,
                                                  )
                                                ],
                                              ),
                                              child: Center(
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      '$counter',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 32,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      'من ${zikr['count']}',
                                                      style: TextStyle(
                                                        color: Colors.white.withOpacity(0.7),
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 30),
                                      const Text(
                                        'اضغط على الدائرة للتسبيح',
                                        style: TextStyle(fontSize: 14, color: Colors.grey),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.touch_app),
                        label: const Text('بدء التسبيح'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E5631),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
