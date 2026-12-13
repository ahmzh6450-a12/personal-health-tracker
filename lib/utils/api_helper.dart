// lib/api_helper.dart

import 'package:http/http.dart'
    as http; // استيراد مكتبة HTTP لإجراء طلبات الشبكة
import 'dart:convert'; // استيراد مكتبة JSON لتحويل البيانات من وإلى JSON

class ApiHelper {
  // دالة لاستدعاء API واسترجاع البيانات
  static Future<Map<String, dynamic>> fetchData(String url) async {
    try {
      final response =
          await http.get(Uri.parse(url)); // إرسال طلب GET إلى الرابط المحدد

      if (response.statusCode == 200) {
        // التحقق إذا كانت استجابة الـ API ناجحة (رمز الحالة 200)
        return jsonDecode(
            response.body); // تحويل الاستجابة إلى كائن Dart (JSON)
      } else {
        // إضافة تفاصيل حول الخطأ في حال حدوث مشكلة
        throw Exception(
            'فشل استرجاع البيانات: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // في حال حدوث استثناء عام (مثل مشكلة في الاتصال بالشبكة)
      throw Exception('حدث خطأ في الاتصال: $e');
    }
  }

  // دالة لإرسال البيانات إلى API باستخدام POST
  static Future<Map<String, dynamic>> sendData(
      String url, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        // التحقق من نجاح الطلب
        return jsonDecode(
            response.body); // تحويل الاستجابة إلى كائن Dart (JSON)
      } else {
        // إضافة تفاصيل حول الخطأ في حال حدوث مشكلة
        throw Exception(
            'فشل إرسال البيانات: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // في حال حدوث استثناء عام (مثل مشكلة في الاتصال بالشبكة)
      throw Exception('حدث خطأ في الاتصال: $e');
    }
  }
}
