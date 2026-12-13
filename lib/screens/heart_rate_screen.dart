import 'package:material_ui/material_ui.dart';
import 'package:health/health.dart';

final Health _health = Health();

class HeartRateScreen extends StatefulWidget {
  const HeartRateScreen({super.key});

  @override
  State<HeartRateScreen> createState() => _HeartRateScreenState();
}

class _HeartRateScreenState extends State<HeartRateScreen> {
  int heartRate = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _measureHeartRate();
  }

  Future<void> _measureHeartRate() async {
    const types = [HealthDataType.HEART_RATE];
    final endTime = DateTime.now();
    final startTime = endTime.subtract(const Duration(days: 1));

    try {
      await _health.configure();
      final requested = await _health.requestAuthorization(types);
      if (!requested) {
        if (mounted) {
          setState(() {
            _errorMessage = 'لم يتم منح إذن قراءة بيانات نبض القلب';
          });
        }
        return;
      }

      final data = await _health.getHealthDataFromTypes(
        types: types,
        startTime: startTime,
        endTime: endTime,
        limit: 1,
      );
      if (!mounted || data.isEmpty) return;

      final value = data.first.value;
      if (value is! NumericHealthValue) {
        throw const FormatException('Expected a numeric heart-rate value');
      }

      setState(() {
        heartRate = value.numericValue.round();
        _errorMessage = null;
      });
    } on UnsupportedError catch (error) {
      _showError(error);
    } on Exception catch (error) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    setState(() {
      _errorMessage = 'تعذر قراءة بيانات نبض القلب: $error';
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _errorMessage != null
        ? 'غير متاح'
        : heartRate >= 60 && heartRate <= 100
            ? 'طبيعي'
            : 'غير طبيعي';
    return Scaffold(
      appBar: AppBar(title: const Text('قياس نبضات القلب')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('معدل نبضات القلب: $heartRate BPM'),
            Text('الحالة: $status'),
            if (_errorMessage != null)
              Text(_errorMessage!, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
