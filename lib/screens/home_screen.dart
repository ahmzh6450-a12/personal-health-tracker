import 'package:material_ui/material_ui.dart';
import 'heart_rate_screen.dart';
import 'input_data_screen.dart'; // استيراد شاشة إدخال البيانات
import 'reports_screen.dart'; // استيراد شاشة التقارير
import 'settings_screen.dart'; // استيراد شاشة الإعدادات
import 'goals_screen.dart';
import 'nutrition_screen.dart';
import '../widgets/data_display_card.dart'; // استيراد الوديجيت لعرض البيانات
import '../services/health_records_repository.dart';

// ويدجيت الشاشة الرئيسية
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, HealthRecordsRepository? repository})
      : repository = repository ?? const FirebaseHealthRecordsRepository();

  final HealthRecordsRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // متغير لتحديد الشاشة المختارة
  int steps = 0; // متغير لحفظ عدد الخطوات
  int sleepHours = 0; // متغير لحفظ عدد ساعات النوم
  int calories = 0; // متغير لحفظ عدد السعرات الحرارية
  int heartRate = 0; // متغير لحفظ معدل نبضات القلب
  late List<Widget> _screens;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _screens = _buildScreens();
    _loadLatestRecord();
  }

  List<Widget> _buildScreens() => [
        HomeScreenContent(
          steps: steps,
          sleepHours: sleepHours,
          calories: calories,
          heartRate: heartRate,
        ),
        InputDataScreen(
          repository: widget.repository,
          updateDataCallback: _updateData,
        ),
        ReportsScreen(repository: widget.repository),
        const SettingsScreen(),
      ];

  Future<void> _loadLatestRecord() async {
    final userId = widget.repository.currentUserId;
    if (userId == null) return;

    try {
      final record = await widget.repository.fetchLatestRecord(userId);
      if (!mounted || record == null) return;

      setState(() {
        steps = record.steps;
        sleepHours = record.sleep;
        calories = record.calories;
        heartRate = record.heartRate;
        _screens = _buildScreens();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    }
  }

  // الدالة المسؤولة عن تغيير الشاشة عند النقر على أي من الأزرار في شريط التنقل السفلي
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // تغيير الفهرس المختار
    });
  }

  // دالة لتحديث البيانات المدخلة
  void _updateData(
    int? newSteps,
    int? newSleepHours,
    int? newCalories,
    int? newHeartRate,
  ) {
    setState(() {
      steps = newSteps ?? 0;
      sleepHours = newSleepHours ?? 0;
      calories = newCalories ?? 0;
      heartRate = newHeartRate ?? 0;
      _screens[0] = HomeScreenContent(
        steps: steps,
        sleepHours: sleepHours,
        calories: calories,
        heartRate: heartRate,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue, // لون خلفية الشريط العلوي
        elevation: 0, // إزالة الظل من الشريط العلوي
        title: Text('متتبع الصحة',
            style: TextStyle(color: Colors.white)), // عنوان التطبيق
        centerTitle: true, // محاذاة العنوان في المنتصف
      ),
      body: Column(
        children: [
          if (_loadError != null)
            MaterialBanner(
              content: Text('تعذر تحميل آخر سجل صحي: $_loadError'),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _loadError = null),
                  child: const Text('إغلاق'),
                ),
              ],
            ),
          Expanded(child: _screens[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex, // تحديد الفهرس الحالي
        onTap: _onItemTapped, // عند النقر على أحد الأزرار في شريط التنقل السفلي
        type: BottomNavigationBarType.fixed, // تحديد نوع شريط التنقل السفلي
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home), // أيقونة الشاشة الرئيسية
            label: 'الرئيسية', // النص المعروض تحت الأيقونة
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.input), // أيقونة إدخال البيانات
            label: 'إدخال البيانات', // النص المعروض تحت الأيقونة
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart), // أيقونة التقارير
            label: 'التقارير', // النص المعروض تحت الأيقونة
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings), // أيقونة الإعدادات
            label: 'الإعدادات', // النص المعروض تحت الأيقونة
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InputDataScreen(
                repository: widget.repository,
                updateDataCallback: _updateData,
              ),
            ),
          );
        },
        backgroundColor: Colors.blue, // لون خلفية الزر
        child: const Icon(Icons.refresh), // أيقونة التحديث
      ),
    );
  }
}

// محتوى الشاشة الرئيسية
class HomeScreenContent extends StatelessWidget {
  final int steps;
  final int sleepHours;
  final int calories;
  final int heartRate;

  const HomeScreenContent({
    super.key,
    required this.steps,
    required this.sleepHours,
    required this.calories,
    required this.heartRate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // الجزء العلوي من الشاشة يحتوي على الإحصائيات الرئيسية
        Container(
          color: Colors.blue, // لون خلفية الحاوية
          padding: EdgeInsets.all(16.0), // المسافات الداخلية
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceAround, // توزيع العناصر بشكل متساوي
            children: [
              _buildMainStat('$steps', 'الخطوات'), // إحصائية الخطوات
              _buildMainStat('${sleepHours}h', 'النوم'), // إحصائية النوم
              _buildMainStat('$calories', 'السعرات'), // إحصائية السعرات
              _buildMainStat('$heartRate', 'نبض القلب'), // إحصائية نبض القلب
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(16.0), // مسافات داخلية للقائمة
            children: [
              // بطاقة عرض النشاط اليومي
              DataDisplayCard(
                title: 'النشاط اليومي',
                subtitle: 'عرض النشاط البدني الخاص بك',
                icon: Icons.directions_walk,
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(title: Text('النشاط اليومي')),
                        body: Center(child: Text('هنا يتم عرض النشاط اليومي')),
                      ),
                    ),
                  );
                },
              ),

              // بطاقة عرض تحليل النوم
              DataDisplayCard(
                title: 'تحليل النوم',
                subtitle: 'تحليل أنماط النوم الخاصة بك',
                icon: Icons.nightlight_round,
                color: Colors.indigo,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(title: Text('تحليل النوم')),
                        body: ListView(
                          children: [
                            ListTile(
                              leading: Icon(Icons.check),
                              title: Text('نصائح للنوم الصحي:'),
                              subtitle: Text(
                                  '• الحصول على 7-8 ساعات ليلاً\n• الذهاب للنوم والاستيقاظ في نفس الوقت كل يوم\n• تجنب الكافيين قبل النوم\n• ممارسة النشاط البدني بانتظام\n'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              // بطاقة لعرض استهلاك السعرات الحرارية
              DataDisplayCard(
                title: 'السعرات الحرارية',
                subtitle: 'عرض استهلاك السعرات اليومية',
                icon: Icons.local_fire_department,
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(title: Text('السعرات الحرارية')),
                        body: ListView(
                          children: [
                            ListTile(
                              leading: Icon(Icons.calendar_today),
                              title: Text('عدد السعرات الحرارية: $calories'),
                              subtitle:
                                  Text('تاريخ ووقت الإدخال: ${DateTime.now()}'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              // بطاقة لقياس نبضات القلب
              DataDisplayCard(
                title: 'قياس نبضات القلب',
                subtitle: 'قياس معدل نبضات قلبك',
                icon: Icons.favorite,
                color: Colors.red,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HeartRateScreen(),
                    ),
                  );
                },
              ),
              DataDisplayCard(
                title: 'الأهداف الصحية',
                subtitle: 'أهداف يومية مقترحة',
                icon: Icons.flag,
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GoalsScreen()),
                ),
              ),
              DataDisplayCard(
                title: 'التغذية',
                subtitle: 'أمثلة تقديرية للسعرات في الوجبات',
                icon: Icons.restaurant_menu,
                color: Colors.deepOrange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NutritionScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // دالة لبناء إحصائية رئيسية مع العنوان
  Widget _buildMainStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white, // لون النص
            fontSize: 28, // حجم الخط
            fontWeight: FontWeight.bold, // جعل الخط عريض
          ),
        ),
        SizedBox(height: 4), // مسافة بين الإحصائية والعنوان
        Text(
          label,
          style: TextStyle(
            color: Colors.white70, // لون النص
            fontSize: 16, // حجم الخط
          ),
        ),
      ],
    );
  }
}
