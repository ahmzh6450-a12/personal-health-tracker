import 'package:cloud_firestore/cloud_firestore.dart';

class NutritionEntry {
  const NutritionEntry({
    required this.id,
    required this.name,
    required this.calories,
    this.createdAt,
  });

  final String id;
  final String name;
  final int calories;
  final DateTime? createdAt;

  factory NutritionEntry.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final timestamp = data['createdAt'];
    return NutritionEntry(
      id: id,
      name: _readString(data, 'name'),
      calories: _readInt(data, 'calories'),
      createdAt: switch (timestamp) {
        Timestamp value => value.toDate(),
        DateTime value => value,
        null => null,
        _ => throw const FormatException('Invalid nutrition timestamp'),
      },
    );
  }

  Map<String, dynamic> toFirestore() => {'name': name, 'calories': calories};

  static String _readString(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is String) return value;
    throw FormatException('Invalid nutrition field: $field');
  }

  static int _readInt(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is int) return value;
    if (value is num && value == value.toInt()) return value.toInt();
    throw FormatException('Invalid nutrition field: $field');
  }
}
