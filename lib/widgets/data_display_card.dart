import 'package:material_ui/material_ui.dart';

class DataDisplayCard extends StatelessWidget {
  final String title; // تعريف متغير العنوان
  final String subtitle; // تعريف متغير العنوان الفرعي
  final IconData icon; // تعريف متغير أيقونة العنصر
  final Color color; // تعريف متغير اللون
  final VoidCallback onTap; // دالة onTap المطلوبة

  // البناء الذي يحدد القيم المدخلة لكل خاصية
  const DataDisplayCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap, // تم تمرير دالة onTap هنا لاستخدامها
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4, // تعيين الارتفاع الظلي للبطاقة
      margin: EdgeInsets.symmetric(
          vertical: 8.0), // تحديد المسافة بين البطاقات عموديًا
      child: ListTile(
        onTap: onTap, // تمرير دالة onTap إلى ListTile ليتم استدعاؤها عند الضغط
        leading: CircleAvatar(
          backgroundColor: color, // تحديد خلفية الدائرة بناءً على اللون المدخل
          child: Icon(icon,
              color: Colors.white), // تعيين الأيقونة داخل الدائرة مع لون أبيض
        ),
        title: Text(title,
            style:
                TextStyle(fontWeight: FontWeight.bold)), // عرض العنوان بخط عريض
        subtitle: Text(subtitle), // عرض العنوان الفرعي
      ),
    );
  }
}
