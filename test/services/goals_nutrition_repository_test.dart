import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_health_tracker/services/goals_repository.dart';
import 'package:personal_health_tracker/services/nutrition_repository.dart';

void main() {
  group('FirebaseGoalsRepository', () {
    test('stores goals in the signed-in user collection and watches them',
        () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirebaseGoalsRepository(
        firestore: firestore,
        currentUserIdProvider: () => 'user-123',
      );

      final goalId = await repository.addGoal(
        'user-123',
        title: 'المشي',
        target: 8000,
        unit: 'خطوة يوميًا',
      );
      final goals = await repository.watchGoals('user-123').first;
      final stored = await firestore
          .collection('users')
          .doc('user-123')
          .collection('goals')
          .doc(goalId)
          .get();
      final otherUserGoals = await firestore
          .collection('users')
          .doc('another-user')
          .collection('goals')
          .get();

      expect(goals.single.title, 'المشي');
      expect(goals.single.target, 8000);
      expect(goals.single.progress, 0);
      expect(goals.single.isCompleted, isFalse);
      expect(repository.currentUserId, 'user-123');
      expect(stored.data()?['createdAt'], isNotNull);
      expect(otherUserGoals.docs, isEmpty);
    });

    test('watches goals newest first', () async {
      final firestore = FakeFirebaseFirestore();
      final collection =
          firestore.collection('users').doc('user-123').collection('goals');
      await collection.doc('older').set({
        'title': 'قديم',
        'target': 10,
        'unit': 'وحدة',
        'progress': 1,
        'isCompleted': false,
        'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
      });
      await collection.doc('newer').set({
        'title': 'جديد',
        'target': 20,
        'unit': 'وحدة',
        'progress': 2,
        'isCompleted': false,
        'createdAt': Timestamp.fromDate(DateTime(2026, 1, 2)),
      });
      final repository = FirebaseGoalsRepository(firestore: firestore);

      final goals = await repository.watchGoals('user-123').first;

      expect(goals.map((goal) => goal.id), ['newer', 'older']);
    });

    test('updates goal details and progress and deletes the goal', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirebaseGoalsRepository(firestore: firestore);
      final goalId = await repository.addGoal(
        'user-123',
        title: 'المشي',
        target: 8000,
        unit: 'خطوة',
      );

      await repository.updateGoal(
        'user-123',
        goalId,
        title: 'المشي اليومي',
        target: 10000,
        unit: 'خطوة',
      );
      await repository.updateGoalProgress(
        'user-123',
        goalId,
        progress: 10000,
        isCompleted: true,
      );

      var goals = await repository.watchGoals('user-123').first;
      expect(goals.single.title, 'المشي اليومي');
      expect(goals.single.target, 10000);
      expect(goals.single.progress, 10000);
      expect(goals.single.isCompleted, isTrue);

      await repository.deleteGoal('user-123', goalId);
      goals = await repository.watchGoals('user-123').first;
      expect(goals, isEmpty);
    });
  });

  group('FirebaseNutritionRepository', () {
    test('stores and watches nutrition entries under the user', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirebaseNutritionRepository(
        firestore: firestore,
        currentUserIdProvider: () => 'user-123',
      );

      final entryId = await repository.addEntry(
        'user-123',
        name: 'وجبة الإفطار',
        calories: 420,
      );
      final entries = await repository.watchEntries('user-123').first;
      final stored = await firestore
          .collection('users')
          .doc('user-123')
          .collection('nutrition_records')
          .doc(entryId)
          .get();

      expect(entries.single.name, 'وجبة الإفطار');
      expect(entries.single.calories, 420);
      expect(entries.single.createdAt, isNotNull);
      expect(stored.data()?['createdAt'], isNotNull);
    });

    test('deletes only the selected nutrition entry', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirebaseNutritionRepository(firestore: firestore);
      final deletedId = await repository.addEntry(
        'user-123',
        name: 'وجبة أولى',
        calories: 300,
      );
      await repository.addEntry(
        'user-123',
        name: 'وجبة ثانية',
        calories: 500,
      );

      await repository.deleteEntry('user-123', deletedId);

      final entries = await repository.watchEntries('user-123').first;
      expect(entries.map((entry) => entry.name), ['وجبة ثانية']);
    });
  });
}
