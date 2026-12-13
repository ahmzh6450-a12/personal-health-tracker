import 'package:cloud_firestore/cloud_firestore.dart';

class HealthRecord {
  const HealthRecord({
    required this.steps,
    required this.sleep,
    required this.calories,
    required this.heartRate,
    this.createdAt,
  });

  final int steps;
  final int sleep;
  final int calories;
  final int heartRate;
  final DateTime? createdAt;

  factory HealthRecord.fromFirestore(Map<String, dynamic> data) {
    final timestamp = data['createdAt'];
    return HealthRecord(
      steps: _readInt(data, 'steps'),
      sleep: _readInt(data, 'sleep'),
      calories: _readInt(data, 'calories'),
      heartRate: _readInt(data, 'heartRate'),
      createdAt: switch (timestamp) {
        Timestamp value => value.toDate(),
        DateTime value => value,
        null => null,
        _ => throw const FormatException('Invalid health record timestamp'),
      },
    );
  }

  Map<String, int> toFirestore() => {
        'steps': steps,
        'sleep': sleep,
        'calories': calories,
        'heartRate': heartRate,
      };

  static int _readInt(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is int) return value;
    if (value is num && value == value.toInt()) return value.toInt();
    throw FormatException('Invalid health record field: $field');
  }
}
