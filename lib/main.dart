import 'package:firebase_core/firebase_core.dart'; // استيراد Firebase Core لتهيئة Firebase
import 'package:material_ui/material_ui.dart'; // استيراد مكتبة واجهة المستخدم
import 'package:personal_health_tracker/screens/home_screen.dart';
import 'package:provider/provider.dart'; // استيراد Provider لإدارة حالة التطبيق
import 'login_file/login_page.dart'; // استيراد صفحة تسجيل الدخول
import 'login_file/register_page.dart'; // استيراد صفحة التسجيل
import 'login_file/forgot_password_page.dart'; // استيراد صفحة استعادة كلمة المرور
import 'screens/input_data_screen.dart'; // استيراد شاشة إدخال البيانات
import 'screens/reports_screen.dart'; // استيراد شاشة التقارير
import 'screens/settings_screen.dart'; // استيراد شاشة الإعدادات
import 'providers/health_provider.dart'; // استيراد مزود الصحة
import 'providers/theme_provider.dart'; // استيراد مزود الثيم

// مزود البيانات الخاص بالمستخدم
class UserProvider with ChangeNotifier {
  String _name = 'John Doe'; // متغير لحفظ اسم المستخدم
  String get name => _name; // دالة للحصول على اسم المستخدم

  // دالة لتحديث اسم المستخدم
  void updateName(String newName) {
    _name = newName; // تحديث الاسم
    notifyListeners(); // إشعار المستمعين بالتحديث
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ضمان تهيئة التطبيقات المصغرة
  await Firebase.initializeApp(); // تهيئة Firebase

  runApp(MyApp()); // تشغيل التطبيق
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => UserProvider()), // توفير UserProvider
        ChangeNotifierProvider(
            create: (_) => HealthProvider()), // توفير HealthProvider
        ChangeNotifierProvider(
            create: (_) => ThemeProvider()), // توفير ThemeProvider
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false, // إخفاء شعار التصحيح
            title: 'Health Tracker', // عنوان التطبيق
            theme: themeProvider.isDarkMode
                ? ThemeData.dark()
                : ThemeData
                    .light(), // تحديد الثيم بناءً على الوضع الليلي/النهاري
            initialRoute: '/', // تحديد الشاشة الأولى عند بدء التشغيل
            routes: {
              '/': (context) => const LoginPage(), // شاشة تسجيل الدخول
              '/home': (context) => const HomeScreen(), // الشاشة الرئيسية
              '/register': (context) => const RegisterPage(), // شاشة التسجيل
              '/forgotPassword': (context) =>
                  const ForgotPasswordPage(), // شاشة استعادة كلمة المرور
              '/input': (context) => InputDataScreen(
                  updateDataCallback: (steps, sleep, calories,
                      heartRate) {}), // شاشة إدخال البيانات
              '/reports': (context) => const ReportsScreen(),
              '/settings': (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
