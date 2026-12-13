import 'package:material_ui/material_ui.dart';
import '../models/health_record.dart';
import '../services/health_records_repository.dart';

typedef HealthDataCallback = void Function(
  int? steps,
  int? sleepHours,
  int? calories,
  int? heartRate,
);

class InputDataScreen extends StatefulWidget {
  const InputDataScreen({
    super.key,
    required this.updateDataCallback,
    HealthRecordsRepository? repository,
  }) : repository = repository ?? const FirebaseHealthRecordsRepository();

  final HealthDataCallback updateDataCallback;
  final HealthRecordsRepository repository;

  @override
  State<InputDataScreen> createState() => _InputDataScreenState();
}

class _InputDataScreenState extends State<InputDataScreen> {
  final _stepsController = TextEditingController();
  final _sleepController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _heartRateController = TextEditingController();

  Future<void> _saveData() async {
    final userId = widget.repository.currentUserId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تسجيل الدخول لحفظ البيانات.')),
      );
      return;
    }

    final steps = int.tryParse(_stepsController.text);
    final sleep = int.tryParse(_sleepController.text);
    final calories = int.tryParse(_caloriesController.text);
    final heartRate = int.tryParse(_heartRateController.text);
    final values = [steps, sleep, calories, heartRate];
    if (values.any((value) => value == null || value < 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال أرقام صحيحة غير سالبة في جميع الحقول.'),
        ),
      );
      return;
    }

    final record = HealthRecord(
      steps: steps!,
      sleep: sleep!,
      calories: calories!,
      heartRate: heartRate!,
    );

    try {
      await widget.repository.saveRecord(userId, record);
      if (!mounted) return;

      widget.updateDataCallback(steps, sleep, calories, heartRate);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ البيانات بنجاح!'),
          backgroundColor: Colors.green,
        ),
      );
      _clearFields();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل حفظ البيانات: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearFields() {
    _stepsController.clear();
    _sleepController.clear();
    _caloriesController.clear();
    _heartRateController.clear();
  }

  @override
  void dispose() {
    _stepsController.dispose();
    _sleepController.dispose();
    _caloriesController.dispose();
    _heartRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدخال البيانات')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField('الخطوات:', 'أدخل عدد الخطوات', _stepsController),
            const SizedBox(height: 16),
            _buildTextField(
              'النوم (بالساعات):',
              'أدخل عدد ساعات النوم',
              _sleepController,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              'السعرات الحرارية:',
              'أدخل عدد السعرات الحرارية',
              _caloriesController,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              'نبضات القلب:',
              'أدخل عدد نبضات القلب',
              _heartRateController,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveData,
              child: const Text('حفظ البيانات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18)),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 12,
            ),
          ),
          onEditingComplete: () => FocusScope.of(context).nextFocus(),
        ),
      ],
    );
  }
}
