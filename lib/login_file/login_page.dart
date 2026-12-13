import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/home_screen.dart'; // للاستفادة من Firebase Authentication

// واجهة تسجيل الدخول
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

// الحالة الخاصة بواجهة تسجيل الدخول
class _LoginPageState extends State<LoginPage> {
  bool _isDarkMode = true; // لتحديد ما إذا كان الوضع الحالي داكنًا أو عاديًا
  bool _obscurePassword = true; // لإخفاء وإظهار كلمة المرور
  final TextEditingController _emailController =
      TextEditingController(); // متحكم بحقل البريد الإلكتروني
  final TextEditingController _passwordController =
      TextEditingController(); // متحكم بحقل كلمة المرور
  bool _emailError =
      false; // متغير لتحديد إذا كان هناك خطأ في البريد الإلكتروني

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // دالة تسجيل الدخول
  void _login() async {
    String email = _emailController.text
        .trim(); // الحصول على البريد الإلكتروني من المستخدم
    String password =
        _passwordController.text.trim(); // الحصول على كلمة المرور من المستخدم

    if (email.isEmpty || password.isEmpty) {
      // التحقق من تعبئة الحقول
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields')), // عرض رسالة خطأ
      );
      return;
    }

    try {
      // محاولة تسجيل الدخول باستخدام Firebase Authentication
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (!mounted) return;
      // الانتقال إلى الشاشة الرئيسية عند نجاح تسجيل الدخول
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains('user-not-found')) {
        // عرض رسالة أن البريد الإلكتروني غير موجود
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Email not found. Please check your email address')),
        );
        setState(() {
          _emailError = true; // تغيير حالة الخطأ في البريد الإلكتروني
        });
      } else if (e.toString().contains('wrong-password')) {
        // عرض رسالة أن كلمة المرور خاطئة
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Incorrect password. Please try again')),
        );
      } else {
        // عرض رسالة خطأ عامة
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: _isDarkMode
            ? Colors.blueGrey.shade900 // لون الخلفية في الوضع الداكن
            : Colors.grey.shade200, // لون الخلفية في الوضع العادي
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0), // إضافة هوامش داخل الصفحة
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center, // محاذاة العناصر في منتصف الصفحة
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // مفتاح التبديل بين الوضع الداكن والعادي
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(_isDarkMode
                        ? 'Dark Mode'
                        : 'Light Mode'), // النص بجانب المفتاح
                    Switch(
                      value: _isDarkMode, // تحديد حالة المفتاح
                      onChanged: (value) {
                        setState(() {
                          _isDarkMode = value; // تغيير الوضع
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 24), // مسافة فارغة

                // الشعار مع تأثير دائري
                Center(
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png', // مسار صورة الشعار
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover, // ضبط الصورة داخل الدائرة
                    ),
                  ),
                ),
                SizedBox(height: 24), // مسافة فارغة

                // العنوان الرئيسي
                Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 28, // حجم الخط
                    fontWeight: FontWeight.bold, // جعل النص غامقًا
                    color:
                        _isDarkMode ? Colors.white : Colors.black, // لون النص
                  ),
                ),
                SizedBox(height: 8), // مسافة فارغة

                // النص الوصفي
                Text(
                  'Sign in to continue',
                  style: TextStyle(
                    fontSize: 16, // حجم الخط
                    color: _isDarkMode
                        ? Colors.blueGrey.shade300
                        : Colors.black54, // لون النص
                  ),
                ),
                SizedBox(height: 32), // مسافة فارغة

                // حقل البريد الإلكتروني
                TextField(
                  controller: _emailController, // متحكم الحقل
                  keyboardType: TextInputType.emailAddress, // نوع الإدخال
                  decoration: InputDecoration(
                    filled: true, // تعبئة خلفية الحقل
                    fillColor: _isDarkMode
                        ? Colors.blueGrey.shade800
                        : Colors.grey.shade300, // لون الخلفية
                    labelText: 'Email', // نص الإشارة
                    labelStyle: TextStyle(
                      color: _isDarkMode
                          ? Colors.blueGrey.shade400
                          : Colors.black54, // لون النص
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), // زوايا مستديرة
                      borderSide: BorderSide.none, // بدون حدود
                    ),
                    prefixIcon: Icon(
                      Icons.email, // أيقونة البريد الإلكتروني
                      color: _isDarkMode
                          ? Colors.blueGrey.shade400
                          : Colors.black54, // لون الأيقونة
                    ),
                    errorText: _emailError
                        ? 'Email not found'
                        : null, // عرض رسالة الخطأ إذا كان البريد غير موجود
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: _emailError
                            ? Colors.red
                            : _isDarkMode
                                ? Colors.white
                                : Colors
                                    .black54, // تغيير لون الحد في حالة الخطأ
                        width: 2,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16), // مسافة فارغة

                // حقل كلمة المرور
                TextField(
                  controller: _passwordController, // متحكم الحقل
                  obscureText: _obscurePassword, // إخفاء النص
                  decoration: InputDecoration(
                    filled: true, // تعبئة خلفية الحقل
                    fillColor: _isDarkMode
                        ? Colors.blueGrey.shade800
                        : Colors.grey.shade300, // لون الخلفية
                    labelText: 'Password', // نص الإشارة
                    labelStyle: TextStyle(
                      color: _isDarkMode
                          ? Colors.blueGrey.shade400
                          : Colors.black54, // لون النص
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), // زوايا مستديرة
                      borderSide: BorderSide.none, // بدون حدود
                    ),
                    prefixIcon: Icon(
                      Icons.lock, // أيقونة القفل
                      color: _isDarkMode
                          ? Colors.blueGrey.shade400
                          : Colors.black54, // لون الأيقونة
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility, // أيقونة إظهار أو إخفاء النص
                        color: _isDarkMode
                            ? Colors.blueGrey.shade400
                            : Colors.black54, // لون الأيقونة
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword =
                              !_obscurePassword; // تبديل حالة النص
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: 16), // مسافة فارغة

                // رابط استعادة كلمة المرور
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context,
                          '/forgotPassword'); // الانتقال لصفحة استعادة كلمة المرور
                    },
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: _isDarkMode
                            ? Colors.tealAccent.shade400
                            : Colors.teal, // لون النص
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16), // مسافة فارغة

                // زر تسجيل الدخول
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _login, // استدعاء دالة تسجيل الدخول
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                          vertical: 16), // إعداد الهوامش الداخلية
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12), // زوايا مستديرة
                      ),
                      backgroundColor: Colors.teal.shade400, // لون الزر
                      elevation: 5, // ارتفاع الزر
                    ),
                    child: Text(
                      'Login',
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.white), // إعداد النص داخل الزر
                    ),
                  ),
                ),
                SizedBox(height: 16), // مسافة فارغة

                // رابط إنشاء حساب جديد
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                          context, '/register'); // الانتقال لصفحة التسجيل
                    },
                    child: RichText(
                      text: TextSpan(
                        text: "Don't have an account? ", // النص الأساسي
                        style: TextStyle(
                          color: _isDarkMode
                              ? Colors.blueGrey.shade300
                              : Colors.black54, // لون النص الأساسي
                        ),
                        children: [
                          TextSpan(
                            text: "Sign Up", // النص المضاف
                            style: TextStyle(
                              fontWeight: FontWeight.bold, // جعل النص غامقًا
                              color: _isDarkMode
                                  ? Colors.tealAccent.shade400
                                  : Colors.teal, // لون النص المضاف
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
