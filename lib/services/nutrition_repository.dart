import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:personal_health_tracker/models/nutrition_entry.dart';

import 'firebase_user_scope.dart';

abstract interface class NutritionRepository {
  String? get currentUserId;

  Stream<List<NutritionEntry>> watchEntries(String userId);

  Future<String> addEntry(
    String userId, {
    required String name,
    required int calories,
  });

  Future<void> deleteEntry(String userId, String entryId);
}

class FirebaseNutritionRepository implements NutritionRepository {
  FirebaseNutritionRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    String? Function()? currentUserIdProvider,
  }) : _userScope = FirebaseUserScope(
          firestore: firestore,
          auth: auth,
          currentUserIdProvider: currentUserIdProvider,
        );

  final FirebaseUserScope _userScope;

  @override
  String? get currentUserId => _userScope.currentUserId;

  @override
  Stream<List<NutritionEntry>> watchEntries(String userId) {
    final firestore = _userScope.firestore;
    if (firestore == null) return Stream.value(const []);

    return _userScope
        .collection(userId, 'nutrition_records')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => NutritionEntry.fromFirestore(
                  document.id,
                  document.data(),
                ),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<String> addEntry(
    String userId, {
    required String name,
    required int calories,
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Must not be empty.');
    }
    if (calories < 0) {
      throw ArgumentError.value(
        calories,
        'calories',
        'Must not be negative.',
      );
    }

    final reference = _userScope.collection(userId, 'nutrition_records').doc();
    await reference.set({
      'name': name.trim(),
      'calories': calories,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  @override
  Future<void> deleteEntry(String userId, String entryId) =>
      _userScope.collection(userId, 'nutrition_records').doc(entryId).delete();
}
