// تعريف فئة DeviceData التي تمثل بيانات الجهاز المتصلة بالتطبيق
class DeviceData {
  String deviceId; // المتغير deviceId لتخزين هوية الجهاز (مثال: UUID)
  String
      deviceName; // المتغير deviceName لتخزين اسم الجهاز (مثل: جهاز تتبع النشاط)
  DateTime syncDate; // المتغير syncDate لتخزين تاريخ ووقت آخر مزامنة للجهاز
  Map<String, dynamic>
      measurements; // المتغير measurements لتخزين البيانات المأخوذة من الجهاز (مثل الخطوات، السعرات، الخ)

  // Constructor لإنشاء كائن جديد من فئة DeviceData مع جميع القيم المطلوبة
  DeviceData({
    required this.deviceId, // تعيين قيمة المتغير deviceId
    required this.deviceName, // تعيين قيمة المتغير deviceName
    required this.syncDate, // تعيين قيمة المتغير syncDate
    required this.measurements, // تعيين قيمة المتغير measurements
  });

  // دالة لاسترجاع آخر قياس استناداً إلى المفتاح (key) المحدد
  dynamic getLastMeasurement(String key) {
    return measurements[key]; // إرجاع القياس المرتبط بالمفتاح المحدد
  }
}
