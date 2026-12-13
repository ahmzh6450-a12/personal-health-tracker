import 'package:material_ui/material_ui.dart';

class CustomButton extends StatelessWidget {
  final String label; // النص الذي سيظهر على الزر
  final VoidCallback onPressed; // الدالة التي سيتم استدعاؤها عند الضغط على الزر
  final Color? backgroundColor; // خيار لتحديد لون خلفية الزر
  final Color? textColor; // خيار لتحديد لون النص داخل الزر
  final double? borderRadius; // خيار لتحديد حواف الزر (التدوير)

  // البناء الذي يحدد النص والدالة المرفقة مع الزر
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = Colors.blue, // تحديد لون خلفية الزر بشكل افتراضي
    this.textColor = Colors.white, // تحديد لون النص بشكل افتراضي
    this.borderRadius = 8.0, // تحديد قيمة افتراضية لتدوير حواف الزر
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed, // ربط الدالة المرسلة عند الضغط على الزر
      style: ElevatedButton.styleFrom(
        foregroundColor: textColor,
        backgroundColor: backgroundColor, // تحديد لون النص
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15), // الحشو
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              borderRadius!), // تدوير الحواف حسب القيمة المحددة
        ),
        textStyle: TextStyle(fontSize: 16), // تحديد حجم الخط للنص داخل الزر
      ),
      child: Text(label), // عرض النص على الزر
    );
  }
}
