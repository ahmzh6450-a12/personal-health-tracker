import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_health_tracker/models/health_record.dart';
import 'package:personal_health_tracker/screens/home_screen.dart';
import 'package:personal_health_tracker/screens/input_data_screen.dart';
import 'package:personal_health_tracker/screens/reports_screen.dart';
import 'package:personal_health_tracker/services/health_records_repository.dart';

class FakeHealthRecordsRepository implements HealthRecordsRepository {
  @override
  String? currentUserId;

  HealthRecord? latestRecord;
  List<HealthRecord> records = [];
  Object? watchError;
  String? savedUserId;
  HealthRecord? savedRecord;

  @override
  Future<HealthRecord?> fetchLatestRecord(String userId) async => latestRecord;

  @override
  Future<void> saveRecord(String userId, HealthRecord record) async {
    savedUserId = userId;
    savedRecord = record;
  }

  @override
  Stream<List<HealthRecord>> watchRecords(String userId) {
    final error = watchError;
    return error == null ? Stream.value(records) : Stream.error(error);
  }
}

void main() {
  testWidgets('health input refuses to save without a signed-in user', (
    tester,
  ) async {
    final repository = FakeHealthRecordsRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: InputDataScreen(
          repository: repository,
          updateDataCallback: (_, __, ___, ____) {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), '1200');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.enterText(find.byType(TextField).at(2), '450');
    await tester.enterText(find.byType(TextField).at(3), '72');
    await tester.tap(find.text('حفظ البيانات'));
    await tester.pump();

    expect(find.text('يرجى تسجيل الدخول لحفظ البيانات.'), findsOneWidget);
    expect(repository.savedRecord, isNull);
  });

  testWidgets('health input stores integer values for the signed-in user', (
    tester,
  ) async {
    final repository = FakeHealthRecordsRepository()
      ..currentUserId = 'user-123';
    await tester.pumpWidget(
      MaterialApp(
        home: InputDataScreen(
          repository: repository,
          updateDataCallback: (_, __, ___, ____) {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), '1200');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.enterText(find.byType(TextField).at(2), '450');
    await tester.enterText(find.byType(TextField).at(3), '72');
    await tester.tap(find.text('حفظ البيانات'));
    await tester.pumpAndSettle();

    expect(repository.savedUserId, 'user-123');
    expect(repository.savedRecord?.steps, 1200);
    expect(repository.savedRecord?.sleep, 8);
    expect(repository.savedRecord?.calories, 450);
    expect(repository.savedRecord?.heartRate, 72);
  });

  testWidgets('home loads the latest record for its signed-in user', (
    tester,
  ) async {
    final repository = FakeHealthRecordsRepository()
      ..currentUserId = 'user-123'
      ..latestRecord = HealthRecord(
        steps: 1200,
        sleep: 8,
        calories: 450,
        heartRate: 72,
        createdAt: DateTime(2026, 12, 11),
      );
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('1200'), findsOneWidget);
    expect(find.text('8h'), findsOneWidget);
    expect(find.text('450'), findsOneWidget);
    expect(find.text('72'), findsOneWidget);
  });

  testWidgets('home remains at zero when Firebase is not initialized', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('0h'), findsOneWidget);
  });

  testWidgets('reports display the signed-in user health records', (
    tester,
  ) async {
    final repository = FakeHealthRecordsRepository()
      ..currentUserId = 'user-123'
      ..records = [
        HealthRecord(
          steps: 1200,
          sleep: 8,
          calories: 450,
          heartRate: 72,
          createdAt: DateTime(2026, 12, 11),
        ),
      ];
    await tester.pumpWidget(
      MaterialApp(home: ReportsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('الخطوات: 1200'), findsOneWidget);
    expect(find.textContaining('نبض القلب: 72'), findsOneWidget);
  });

  testWidgets('reports handle no Firebase initialization without throwing', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ReportsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد سجلات صحية'), findsOneWidget);
  });

  testWidgets('reports display a readable message when loading fails', (
    tester,
  ) async {
    final repository = FakeHealthRecordsRepository()
      ..currentUserId = 'user-123'
      ..watchError = Exception('permission denied');
    await tester.pumpWidget(
      MaterialApp(home: ReportsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('تعذر تحميل التقارير'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });
}
