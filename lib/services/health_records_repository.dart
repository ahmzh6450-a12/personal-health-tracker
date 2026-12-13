import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/health_record.dart';

abstract interface class HealthRecordsRepository {
  String? get currentUserId;

  Future<void> saveRecord(String userId, HealthRecord record);

  Future<HealthRecord?> fetchLatestRecord(String userId);

  Stream<List<HealthRecord>> watchRecords(String userId);
}

class FirebaseHealthRecordsRepository implements HealthRecordsRepository {
  const FirebaseHealthRecordsRepository();

  @override
  String? get currentUserId {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance.currentUser?.uid;
  }

  CollectionReference<Map<String, dynamic>> _records(String userId) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('health_records');

  @override
  Future<void> saveRecord(String userId, HealthRecord record) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase must be initialized before saving records.');
    }

    await _records(userId).add({
      ...record.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<HealthRecord?> fetchLatestRecord(String userId) async {
    if (Firebase.apps.isEmpty) return null;

    final snapshot = await _records(userId)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return HealthRecord.fromFirestore(snapshot.docs.first.data());
  }

  @override
  Stream<List<HealthRecord>> watchRecords(String userId) {
    if (Firebase.apps.isEmpty) return const Stream.empty();

    return _records(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => HealthRecord.fromFirestore(document.data()))
              .toList(growable: false),
        );
  }
}
