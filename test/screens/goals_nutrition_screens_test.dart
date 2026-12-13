import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_health_tracker/models/health_goal.dart';
import 'package:personal_health_tracker/models/nutrition_entry.dart';
import 'package:personal_health_tracker/screens/goals_screen.dart';
import 'package:personal_health_tracker/screens/nutrition_screen.dart';
import 'package:personal_health_tracker/services/goals_repository.dart';
import 'package:personal_health_tracker/services/nutrition_repository.dart';

class FakeGoalsRepository implements GoalsRepository {
  @override
  String? currentUserId = 'user-123';
  final List<HealthGoal> goals = [];
  final List<({int progress, bool isCompleted})> progressUpdates = [];
  String? deletedGoalId;
  Object? streamError;
  Stream<List<HealthGoal>> Function()? streamFactory;
  int _nextId = 0;

  @override
  Stream<List<HealthGoal>> watchGoals(String userId) =>
      streamFactory?.call() ??
      (streamError == null
          ? Stream.value(List.unmodifiable(goals))
          : Stream.error(streamError!));

  @override
  Future<String> addGoal(
    String userId, {
    required String title,
    required int target,
    required String unit,
  }) async {
    final id = 'goal-${_nextId++}';
    goals.add(
      HealthGoal(
        id: id,
        title: title,
        target: target,
        unit: unit,
        progress: 0,
        isCompleted: false,
      ),
    );
    return id;
  }

  @override
  Future<void> updateGoal(
    String userId,
    String goalId, {
    required String title,
    required int target,
    required String unit,
  }) async {
    final index = goals.indexWhere((goal) => goal.id == goalId);
    final previous = goals[index];
    goals[index] = HealthGoal(
      id: goalId,
      title: title,
      target: target,
      unit: unit,
      progress: previous.progress,
      isCompleted: previous.isCompleted,
      createdAt: previous.createdAt,
    );
  }

  @override
  Future<void> updateGoalProgress(
    String userId,
    String goalId, {
    required int progress,
    required bool isCompleted,
  }) async {
    progressUpdates.add((progress: progress, isCompleted: isCompleted));
    final index = goals.indexWhere((goal) => goal.id == goalId);
    if (index != -1) {
      final previous = goals[index];
      goals[index] = HealthGoal(
        id: goalId,
        title: previous.title,
        target: previous.target,
        unit: previous.unit,
        progress: progress,
        isCompleted: isCompleted,
        createdAt: previous.createdAt,
      );
    }
  }

  @override
  Future<void> deleteGoal(String userId, String goalId) async {
    deletedGoalId = goalId;
    goals.removeWhere((goal) => goal.id == goalId);
  }
}

class FakeNutritionRepository implements NutritionRepository {
  @override
  String? currentUserId = 'user-123';
  final List<NutritionEntry> entries = [];
  String? deletedEntryId;
  Object? streamError;
  Stream<List<NutritionEntry>> Function()? streamFactory;
  int _nextId = 0;

  @override
  Stream<List<NutritionEntry>> watchEntries(String userId) =>
      streamFactory?.call() ??
      (streamError == null
          ? Stream.value(List.unmodifiable(entries))
          : Stream.error(streamError!));

  @override
  Future<String> addEntry(
    String userId, {
    required String name,
    required int calories,
  }) async {
    final id = 'entry-${_nextId++}';
    entries.add(
      NutritionEntry(
        id: id,
        name: name,
        calories: calories,
        createdAt: DateTime.now(),
      ),
    );
    return id;
  }

  @override
  Future<void> deleteEntry(String userId, String entryId) async {
    deletedEntryId = entryId;
    entries.removeWhere((entry) => entry.id == entryId);
  }
}

void main() {
  group('GoalsScreen', () {
    testWidgets('shows sign-in guidance when Firebase has no user', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: GoalsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('يرجى تسجيل الدخول لعرض أهدافك.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows a loading state then an empty state', (tester) async {
      final controller = StreamController<List<HealthGoal>>();
      final repository = FakeGoalsRepository()
        ..streamFactory = () => controller.stream;
      addTearDown(controller.close);

      await tester.pumpWidget(
        MaterialApp(home: GoalsScreen(repository: repository)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      controller.add([]);
      await tester.pumpAndSettle();
      expect(find.text('لا توجد أهداف بعد'), findsOneWidget);
    });

    testWidgets('requires a signed-in user before showing goal controls', (
      tester,
    ) async {
      final repository = FakeGoalsRepository()..currentUserId = null;
      await tester.pumpWidget(
        MaterialApp(home: GoalsScreen(repository: repository)),
      );

      expect(find.text('يرجى تسجيل الدخول لعرض أهدافك.'), findsOneWidget);
      expect(find.byTooltip('إضافة هدف'), findsNothing);
    });

    testWidgets('adds a goal and marks it complete', (tester) async {
      final repository = FakeGoalsRepository();
      await tester.pumpWidget(
        MaterialApp(home: GoalsScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('إضافة هدف'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('goal-title')), 'المشي');
      await tester.enterText(find.byKey(const ValueKey('goal-target')), '8000');
      await tester.enterText(find.byKey(const ValueKey('goal-unit')), 'خطوة');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      expect(find.text('المشي'), findsOneWidget);
      expect(repository.goals.single.target, 8000);

      await tester.tap(find.byTooltip('تحديث التقدم'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('goal-progress')),
        '3500',
      );
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      expect(repository.progressUpdates.single.progress, 3500);
      expect(repository.progressUpdates.single.isCompleted, isFalse);

      await tester.tap(find.byTooltip('إتمام الهدف'));
      await tester.pumpAndSettle();

      expect(repository.progressUpdates.last.progress, 8000);
      expect(repository.progressUpdates.last.isCompleted, isTrue);
      expect(find.text('مكتمل'), findsOneWidget);

      await tester.tap(find.byTooltip('تعديل الهدف'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('goal-title')),
        'المشي اليومي',
      );
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      expect(repository.goals.single.title, 'المشي اليومي');
    });

    testWidgets('deletes a goal after confirmation', (tester) async {
      final repository = FakeGoalsRepository()
        ..goals.add(
          HealthGoal(
            id: 'goal-1',
            title: 'النوم',
            target: 8,
            unit: 'ساعات',
            progress: 2,
            isCompleted: false,
          ),
        );
      await tester.pumpWidget(
        MaterialApp(home: GoalsScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('حذف الهدف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف').last);
      await tester.pumpAndSettle();

      expect(repository.deletedGoalId, 'goal-1');
      expect(find.text('لا توجد أهداف بعد'), findsOneWidget);
    });

    testWidgets('shows a recoverable error when goals fail to load', (
      tester,
    ) async {
      final repository = FakeGoalsRepository()
        ..streamError = Exception('permission denied');
      await tester.pumpWidget(
        MaterialApp(home: GoalsScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('تعذر تحميل الأهداف'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      repository.streamError = null;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد أهداف بعد'), findsOneWidget);
    });
  });

  group('NutritionScreen', () {
    testWidgets('shows sign-in guidance when Firebase has no user', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: NutritionScreen()));
      await tester.pumpAndSettle();

      expect(
          find.text('يرجى تسجيل الدخول لعرض سجلات التغذية.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets("adds an item, shows today's total, and deletes the item", (
      tester,
    ) async {
      final repository = FakeNutritionRepository();
      await tester.pumpWidget(
        MaterialApp(home: NutritionScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('إضافة وجبة'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('nutrition-name')),
        'إفطار',
      );
      await tester.enterText(
        find.byKey(const ValueKey('nutrition-calories')),
        '420',
      );
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      expect(find.text('إفطار'), findsOneWidget);
      expect(find.text('إجمالي سعرات اليوم'), findsOneWidget);
      expect(find.text('420 سعرة'), findsOneWidget);

      await tester.tap(find.byTooltip('حذف وجبة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف').last);
      await tester.pumpAndSettle();

      expect(repository.deletedEntryId, 'entry-0');
      expect(find.text('0 سعرة'), findsOneWidget);
      expect(find.text('لا توجد سجلات تغذية'), findsOneWidget);
    });

    testWidgets('shows a loading state then an empty nutrition state', (
      tester,
    ) async {
      final controller = StreamController<List<NutritionEntry>>();
      final repository = FakeNutritionRepository()
        ..streamFactory = () => controller.stream;
      addTearDown(controller.close);

      await tester.pumpWidget(
        MaterialApp(home: NutritionScreen(repository: repository)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      controller.add([]);
      await tester.pumpAndSettle();
      expect(find.text('لا توجد سجلات تغذية'), findsOneWidget);
    });

    testWidgets('requires a signed-in user before showing meal controls', (
      tester,
    ) async {
      final repository = FakeNutritionRepository()..currentUserId = null;
      await tester.pumpWidget(
        MaterialApp(home: NutritionScreen(repository: repository)),
      );

      expect(
          find.text('يرجى تسجيل الدخول لعرض سجلات التغذية.'), findsOneWidget);
      expect(find.byTooltip('إضافة وجبة'), findsNothing);
    });

    testWidgets('daily calorie total excludes entries from previous days', (
      tester,
    ) async {
      final repository = FakeNutritionRepository()
        ..entries.addAll([
          NutritionEntry(
            id: 'yesterday',
            name: 'سجل سابق',
            calories: 900,
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
          NutritionEntry(
            id: 'today',
            name: 'سجل اليوم',
            calories: 250,
            createdAt: DateTime.now(),
          ),
        ]);
      await tester.pumpWidget(
        MaterialApp(home: NutritionScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.text('250 سعرة'), findsOneWidget);
      expect(find.text('1150 سعرة'), findsNothing);
    });

    testWidgets('shows a recoverable error when nutrition fails to load', (
      tester,
    ) async {
      final repository = FakeNutritionRepository()
        ..streamError = Exception('permission denied');
      await tester.pumpWidget(
        MaterialApp(home: NutritionScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('تعذر تحميل سجلات التغذية'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      repository.streamError = null;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد سجلات تغذية'), findsOneWidget);
    });
  });
}
