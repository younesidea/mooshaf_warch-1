import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkService {
  // التحقق من الاتصال بالإنترنت
  static Future<bool> isConnected() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  // إجراء طلب GET
  static Future<Map<String, dynamic>> get(String url) async {
    try {
      if (!await isConnected()) {
        throw Exception('لا يوجد اتصال بالإنترنت');
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('فشل تحميل البيانات: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('خطأ في الاتصال: ${e.toString()}');
    }
  }

  // إجراء طلب POST
  static Future<Map<String, dynamic>> post(String url, Map<String, dynamic> data) async {
    try {
      if (!await isConnected()) {
        throw Exception('لا يوجد اتصال بالإنترنت');
      }

      final response = await http.post(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('فشل إرسال البيانات: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('خطأ في الاتصال: ${e.toString()}');
    }
  }

  // تحميل ملف
  static Future<http.StreamedResponse> downloadFile(String url, String savePath) async {
    try {
      if (!await isConnected()) {
        throw Exception('لا يوجد اتصال بالإنترنت');
      }

      final request = http.Request('GET', Uri.parse(url));
      final client = http.Client();
      final response = await client.send(request);

      if (response.statusCode == 200) {
        return response;
      } else {
        throw Exception('فشل تحميل الملف: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('خطأ في الاتصال: ${e.toString()}');
    }
  }
}
