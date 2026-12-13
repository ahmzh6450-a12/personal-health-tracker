// تعريف فئة UserData التي تمثل بيانات المستخدم
class UserData {
  final String name; // تعريف المتغير name لتخزين اسم المستخدم
  final int age; // تعريف المتغير age لتخزين عمر المستخدم
  final double weight; // تعريف المتغير weight لتخزين وزن المستخدم
  final double height; // تعريف المتغير height لتخزين طول المستخدم

  // Constructor لإنشاء كائن من فئة UserData مع القيم المطلوبة
  UserData({
    required this.name, // تعيين قيمة المتغير name
    required this.age, // تعيين قيمة المتغير age
    required this.weight, // تعيين قيمة المتغير weight
    required this.height, // تعيين قيمة المتغير height
  });

  // دالة toJson لتحويل كائن UserData إلى خريطة (Map) يمكن إرسالها في طلبات HTTP أو تخزينها
  Map<String, dynamic> toJson() {
    return {
      'name': name, // تحويل اسم المستخدم إلى مفتاح-قيمة
      'age': age, // تحويل عمر المستخدم إلى مفتاح-قيمة
      'weight': weight, // تحويل وزن المستخدم إلى مفتاح-قيمة
      'height': height, // تحويل طول المستخدم إلى مفتاح-قيمة
    };
  }
}
