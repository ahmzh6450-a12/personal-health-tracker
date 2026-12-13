import 'package:material_ui/material_ui.dart';
import '../models/health_record.dart';

class HealthProvider with ChangeNotifier {
  final List<HealthRecord> _healthRecords = [];
  List<HealthRecord> get healthRecords => _healthRecords;

  void setHealthRecords(List<HealthRecord> healthRecords) {
    _healthRecords
      ..clear()
      ..addAll(healthRecords);
    notifyListeners();
  }

  void addHealthRecord(HealthRecord record) {
    _healthRecords.add(record);
    notifyListeners();
  }
}
