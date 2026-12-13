import 'strings.dart'; // استيراد ملف strings.dart الذي يحتوي على النصوص المحلية

// فئة LocalizationService المسؤولة عن استرجاع النصوص المحلية من ملف Strings
class LocalizationService {
  // دالة لإرجاع عنوان التطبيق
  static String getAppTitle() {
    return Strings.appTitle; // إرجاع النص المخزن في Strings.appTitle
  }

  // دالة لإرجاع عنوان شاشة الرئيسية
  static String getHomeScreenTitle() {
    return Strings
        .homeScreenTitle; // إرجاع النص المخزن في Strings.homeScreenTitle
  }

  // دالة لإرجاع عنوان شاشة إدخال البيانات
  static String getInputDataScreenTitle() {
    return Strings
        .inputDataScreenTitle; // إرجاع النص المخزن في Strings.inputDataScreenTitle
  }

  // دالة لإرجاع عنوان شاشة التقارير
  static String getReportsScreenTitle() {
    return Strings
        .reportsScreenTitle; // إرجاع النص المخزن في Strings.reportsScreenTitle
  }

  // دالة لإرجاع النص الخاص بـ "الخطوات"
  static String getSteps() {
    return Strings.steps; // إرجاع النص المخزن في Strings.steps
  }

  // دالة لإرجاع النص الخاص بـ "النوم"
  static String getSleep() {
    return Strings.sleep; // إرجاع النص المخزن في Strings.sleep
  }

  // دالة لإرجاع النص الخاص بـ "السعرات"
  static String getCalories() {
    return Strings.calories; // إرجاع النص المخزن في Strings.calories
  }

  // دالة لإرجاع النص الخاص بـ "النشاط اليومي"
  static String getDailyActivity() {
    return Strings.dailyActivity; // إرجاع النص المخزن في Strings.dailyActivity
  }

  // دالة لإرجاع النص الخاص بـ "تحليل النوم"
  static String getSleepAnalysis() {
    return Strings.sleepAnalysis; // إرجاع النص المخزن في Strings.sleepAnalysis
  }

  // دالة لإرجاع النص الخاص بـ "استهلاك السعرات"
  static String getCalorieIntake() {
    return Strings.calorieIntake; // إرجاع النص المخزن في Strings.calorieIntake
  }

  // دالة لإرجاع النص الخاص بـ "التقرير الصحي"
  static String getHealthReport() {
    return Strings.healthReport; // إرجاع النص المخزن في Strings.healthReport
  }
}
