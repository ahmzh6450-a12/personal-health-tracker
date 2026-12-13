import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // تعريف المتحكمات للحفاظ على البيانات المدخلة في الحقول
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // متغيرات للتحكم في إظهار أو إخفاء كلمة المرور
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // دالة لتسجيل المستخدم في Firebase
  Future<void> _registerUser() async {
    // التأكد من أن كلمة المرور وتأكيد كلمة المرور متطابقتين
    if (_passwordController.text == _confirmPasswordController.text) {
      try {
        // تسجيل المستخدم باستخدام البريد الإلكتروني وكلمة المرور في Firebase
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text,
          password: _passwordController.text,
        );

        // حفظ بيانات المستخدم في Firestore بعد التسجيل
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user?.uid)
            .set({
          'name': _nameController.text, // حفظ اسم المستخدم
          'email': _emailController.text, // حفظ البريد الإلكتروني
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('User registered successfully!')));
        Navigator.pushReplacementNamed(context, '/home');
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message ?? 'Error')));
      }
    } else {
      // إذا كانت كلمة المرور وتأكيد كلمة المرور غير متطابقتين
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Passwords do not match')));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50, // لون الخلفية
      body: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 20, vertical: 40), // إضافة المسافات داخل الصفحة
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // محاذاة العناصر لليسار
          children: [
            // العنوان الرئيسي للصفحة
            Text(
              'Register',
              style: TextStyle(
                fontSize: 34, // حجم الخط الكبير
                fontWeight: FontWeight.bold, // جعل النص غامق
                color: Colors.green.shade800, // لون النص
              ),
            ),
            SizedBox(height: 10), // مسافة بين النصوص
            Text(
              'Create your account', // نص توضيحي
              style: TextStyle(
                fontSize: 18, // حجم الخط
                color: Colors.green.shade600, // لون النص
              ),
            ),
            SizedBox(height: 30), // مسافة قبل الحقول

            // حقل إدخال الاسم
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name', // نص الإرشاد
                labelStyle:
                    TextStyle(color: Colors.green.shade700), // لون نص الإرشاد
                enabledBorder: OutlineInputBorder(
                  // الحدود عند الحالة العادية
                  borderSide: BorderSide(color: Colors.green),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  // الحدود عند التركيز
                  borderSide: BorderSide(color: Colors.green.shade800),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 15), // مسافة بين الحقول

            // حقل إدخال البريد الإلكتروني
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email', // نص الإرشاد
                labelStyle: TextStyle(color: Colors.green.shade700),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green.shade800),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 15), // مسافة بين الحقول

            // حقل إدخال كلمة المرور
            TextField(
              controller: _passwordController,
              obscureText:
                  !_isPasswordVisible, // إخفاء النص إذا كانت _isPasswordVisible = false
              decoration: InputDecoration(
                labelText: 'Password', // نص الإرشاد
                labelStyle: TextStyle(color: Colors.green.shade700),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off, // تغيير الأيقونة
                    color: Colors.green.shade700,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible =
                          !_isPasswordVisible; // تغيير حالة إظهار/إخفاء كلمة المرور
                    });
                  },
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green.shade800),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 15), // مسافة بين الحقول

            // حقل تأكيد كلمة المرور
            TextField(
              controller: _confirmPasswordController,
              obscureText:
                  !_isConfirmPasswordVisible, // إخفاء النص إذا كانت _isConfirmPasswordVisible = false
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                labelStyle: TextStyle(color: Colors.green.shade700),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isConfirmPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off, // تغيير الأيقونة
                    color: Colors.green.shade700,
                  ),
                  onPressed: () {
                    setState(() {
                      _isConfirmPasswordVisible =
                          !_isConfirmPasswordVisible; // تغيير حالة إظهار/إخفاء كلمة المرور
                    });
                  },
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green.shade800),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 30), // مسافة أسفل الحقول

            // زر التسجيل
            SizedBox(
              width: double.infinity, // جعل الزر يمتد عبر عرض الصفحة
              child: ElevatedButton(
                onPressed:
                    _registerUser, // استدعاء دالة التسجيل عند الضغط على الزر
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700, // لون الزر
                  padding: EdgeInsets.symmetric(vertical: 15), // ارتفاع الزر
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10), // حواف مستديرة
                  ),
                ),
                child: Text(
                  'Register', // النص داخل الزر
                  style: TextStyle(
                      fontSize: 16, color: Colors.white), // تنسيق النص
                ),
              ),
            ),

            Spacer(), // دفع النص للأسفل

            // رابط لتوجيه المستخدم إلى صفحة تسجيل الدخول إذا كان لديه حساب بالفعل
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context); // العودة إلى صفحة تسجيل الدخول
                },
                child: RichText(
                  text: TextSpan(
                    text: 'I have an account? ', // نص التوجيه
                    style: TextStyle(color: Colors.green.shade700), // لون النص
                    children: [
                      TextSpan(
                        text: 'Login', // نص قابل للنقر
                        style: TextStyle(
                            color: Colors.green.shade800,
                            fontWeight: FontWeight.bold), // تنسيق النص
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
