import 'package:cloud_firestore/cloud_firestore.dart';

class HealthGoal {
  const HealthGoal({
    required this.id,
    required this.title,
    required this.target,
    required this.unit,
    required this.progress,
    required this.isCompleted,
    this.createdAt,
  });

  final String id;
  final String title;
  final int target;
  final String unit;
  final int progress;
  final bool isCompleted;
  final DateTime? createdAt;

  factory HealthGoal.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final timestamp = data['createdAt'];
    return HealthGoal(
      id: id,
      title: _readString(data, 'title'),
      target: _readInt(data, 'target'),
      unit: _readString(data, 'unit'),
      progress: _readInt(data, 'progress'),
      isCompleted: _readBool(data, 'isCompleted'),
      createdAt: switch (timestamp) {
        Timestamp value => value.toDate(),
        DateTime value => value,
        null => null,
        _ => throw const FormatException('Invalid goal timestamp'),
      },
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'target': target,
        'unit': unit,
        'progress': progress,
        'isCompleted': isCompleted,
      };

  static String _readString(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is String) return value;
    throw FormatException('Invalid goal field: $field');
  }

  static int _readInt(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is int) return value;
    if (value is num && value == value.toInt()) return value.toInt();
    throw FormatException('Invalid goal field: $field');
  }

  static bool _readBool(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is bool) return value;
    throw FormatException('Invalid goal field: $field');
  }
}
