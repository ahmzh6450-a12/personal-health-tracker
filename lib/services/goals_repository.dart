import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:personal_health_tracker/models/health_goal.dart';

import 'firebase_user_scope.dart';

abstract interface class GoalsRepository {
  String? get currentUserId;

  Stream<List<HealthGoal>> watchGoals(String userId);

  Future<String> addGoal(
    String userId, {
    required String title,
    required int target,
    required String unit,
  });

  Future<void> updateGoal(
    String userId,
    String goalId, {
    required String title,
    required int target,
    required String unit,
  });

  Future<void> updateGoalProgress(
    String userId,
    String goalId, {
    required int progress,
    required bool isCompleted,
  });

  Future<void> deleteGoal(String userId, String goalId);
}

class FirebaseGoalsRepository implements GoalsRepository {
  FirebaseGoalsRepository({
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
  Stream<List<HealthGoal>> watchGoals(String userId) {
    final firestore = _userScope.firestore;
    if (firestore == null) return Stream.value(const []);

    return _userScope
        .collection(userId, 'goals')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    HealthGoal.fromFirestore(document.id, document.data()),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<String> addGoal(
    String userId, {
    required String title,
    required int target,
    required String unit,
  }) async {
    _validateGoal(title: title, target: target, unit: unit);
    final reference = _userScope.collection(userId, 'goals').doc();
    await reference.set({
      'title': title.trim(),
      'target': target,
      'unit': unit.trim(),
      'progress': 0,
      'isCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  @override
  Future<void> updateGoal(
    String userId,
    String goalId, {
    required String title,
    required int target,
    required String unit,
  }) async {
    _validateGoal(title: title, target: target, unit: unit);
    await _userScope.collection(userId, 'goals').doc(goalId).update({
      'title': title.trim(),
      'target': target,
      'unit': unit.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateGoalProgress(
    String userId,
    String goalId, {
    required int progress,
    required bool isCompleted,
  }) async {
    if (progress < 0) {
      throw ArgumentError.value(progress, 'progress', 'Must not be negative.');
    }
    await _userScope.collection(userId, 'goals').doc(goalId).update({
      'progress': progress,
      'isCompleted': isCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteGoal(String userId, String goalId) =>
      _userScope.collection(userId, 'goals').doc(goalId).delete();

  static void _validateGoal({
    required String title,
    required int target,
    required String unit,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Must not be empty.');
    }
    if (target <= 0) {
      throw ArgumentError.value(target, 'target', 'Must be greater than zero.');
    }
    if (unit.trim().isEmpty) {
      throw ArgumentError.value(unit, 'unit', 'Must not be empty.');
    }
  }
}
