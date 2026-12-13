# متتبع الصحة الشخصي

تطبيق Flutter لتسجيل الخطوات والنوم والسعرات ونبض القلب، مع تقارير وأهداف صحية
وأمثلة غذائية، وتسجيل الدخول عبر Firebase Email/Password.

## التشغيل

1. ثبّت Flutter 3.50.1 أو أحدث مستقر، وAndroid SDK API 37، وJDK 17 أو أحدث.
   يستخدم Gradle Wrapper 9.5.0 وAGP 9.3.1 وKotlin 2.4.20.
2. أعد إعداد Firebase للمشروع باستخدام FlutterFire CLI (`flutterfire configure`).
   يتوفر إعداد Firebase Android مسبقًا؛ تحقّق من أن معرّف التطبيق في Firebase
   يطابق `com.example.personal_health_tracker`.
3. فعّل Email/Password في Firebase Authentication وأنشئ قاعدة Firestore.
4. انشر قواعد الأمان من [`firestore.rules`](./firestore.rules) في Firebase.
   تحفظ سجلات الصحة في `users/{uid}/health_records`، والأهداف في
   `users/{uid}/goals`، والتغذية في `users/{uid}/nutrition_records`؛ لا يقرأها
   أو يكتبها إلا المستخدم صاحب `uid`.
5. شغّل:

   ```powershell
   flutter pub get
   flutter run
   ```

## النطاق والقيود المعروفة

- تسجيل Google وFacebook غير موصول؛ تظهر رسالة توضح ذلك بدل تنفيذ تسجيل دخول وهمي.
- تسجيل الدخول بالبريد وكلمة المرور وإنشاء الحساب يتطلبان تفعيل Firebase
  وإعداد التطبيق الصحيح.
- تُحفظ قيم الخطوات والنوم والسعرات ونبض القلب مع `createdAt`. تعرض الشاشة
  الرئيسية آخر سجل، وتعرض التقارير السجلات الأحدث أولًا.
- تأكد من نشر قواعد Firestore قبل تشغيل الحفظ والقراءة؛ القواعد المحلية لا تُطبّق
  تلقائيًا على مشروع Firebase.
- الأهداف والوجبات تُحفظ لكل مستخدم في Firestore. يعرض التطبيق سعرات سجلات
  اليوم اعتمادًا على وقت الخادم في كل سجل.
- Firebase مضبوط حاليًا لـ Android فقط. أعد إعداد iOS والويب قبل تشغيلهما.
- يتطلب تكامل Health Connect في Android API 26 كحد أدنى وبيانات نبض القلب
  وصلاحياتها؛ إعدادات Manifest الحالية مهيأة لقراءة نبض القلب. أضف رابط سياسة
  الخصوصية ومسار شاشة الاستخدام قبل النشر إلى Google Play.
- لا تضع مفاتيح API أو أسرارًا في تطبيق العميل أو في مستودع عام. استخدم خدمة
  خلفية للمفاتيح السرية.

## التحقق

يشغّل GitHub Actions التحليل والاختبارات وبناء APK عند كل Push وPull Request،
ويرفع APK تجريبيًا كـ Artifact دون الحاجة إلى أسرار CI.

```powershell
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```
