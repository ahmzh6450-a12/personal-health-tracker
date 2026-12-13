import 'package:material_ui/material_ui.dart'; // استيراد مكتبة واجهة المستخدم
import '../models/user_data.dart'; // استيراد نموذج البيانات للمستخدم

class UserProvider with ChangeNotifier {
  // UserProvider باستخدام `ChangeNotifier` للتنبيه بالتغييرات
  UserData? _userData; // متغير خاص لحفظ بيانات المستخدم

  UserData? get userData => _userData; // دالة getter للحصول على بيانات المستخدم

  // دالة لتعيين بيانات المستخدم
  void setUserData(UserData userData) {
    _userData = userData; // تعيين البيانات
    notifyListeners(); // تنبيه المستمعين (Widgets) بالتغيير في البيانات
  }

  // دالة لإلغاء تعيين بيانات المستخدم (مثل تسجيل الخروج)
  void clearUserData() {
    _userData = null; // إلغاء تعيين البيانات
    notifyListeners(); // تنبيه المستمعين بالتغيير
  }
}
