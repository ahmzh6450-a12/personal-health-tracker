import 'package:material_ui/material_ui.dart'; // استيراد مكتبة واجهة المستخدم

class AppTextStyles {
  // تعريف نمط النص الخاص بعنوان التطبيق
  static const titleTextStyle = TextStyle(
    fontSize: 24, // تعيين حجم الخط إلى 24
    fontWeight: FontWeight.bold, // تعيين وزن الخط ليكون غامق (Bold)
  );

  // تعريف نمط النص الخاص بالنصوص العامة أو النصوص في الجسم
  static const bodyTextStyle = TextStyle(
    fontSize: 16, // تعيين حجم الخط إلى 16
    color: Colors.black54, // تعيين لون النص إلى اللون الأسود مع شفافية 54%
  );
}
