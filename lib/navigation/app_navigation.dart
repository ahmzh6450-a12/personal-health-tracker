import 'package:material_ui/material_ui.dart';
import '../screens/home_screen.dart'; // استيراد الشاشة الرئيسية
import '../screens/input_data_screen.dart'; // استيراد شاشة إدخال البيانات
import '../screens/reports_screen.dart'; // استيراد شاشة التقارير

// تعريف فئة AppNavigation المسؤولة عن التنقل بين الشاشات
class AppNavigation {
  // تعريف مفتاح GlobalKey الخاص بملاحة التنقل (Navigator) لاستخدامه عبر التطبيق
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // دالة generateRoute التي تقوم بتحديد المسار (Route) الذي سيتم فتحه بناءً على settings.name
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // حالة الانتقال إلى الشاشة الرئيسية
      case '/':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      // حالة الانتقال إلى شاشة إدخال البيانات
      case '/input':
        return MaterialPageRoute(
            builder: (_) => InputDataScreen(
                updateDataCallback:
                    (steps, sleepHours, calories, heartRate) {}));
      // حالة الانتقال إلى شاشة التقارير
      case '/reports':
        return MaterialPageRoute(builder: (_) => const ReportsScreen());
      // في حال عدم تحديد المسار، يتم الانتقال إلى الشاشة الرئيسية كإجراء افتراضي
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }

  // دالة navigateTo للتنقل بين الشاشات باستخدام اسم المسار (routeName)
  static void navigateTo(String routeName) {
    // استخدام المفتاح navigatorKey للانتقال إلى المسار المطلوب
    navigatorKey.currentState?.pushNamed(routeName);
  }

  // دالة goBack للرجوع إلى الشاشة السابقة
  static void goBack() {
    // استخدام المفتاح navigatorKey للعودة إلى الشاشة السابقة
    navigatorKey.currentState?.pop();
  }
}
