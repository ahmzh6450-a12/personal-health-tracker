import 'package:material_ui/material_ui.dart';
import '../models/health_record.dart';
import '../services/health_records_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, HealthRecordsRepository? repository})
      : repository = repository ?? const FirebaseHealthRecordsRepository();

  final HealthRecordsRepository repository;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String? _userId;
  Stream<List<HealthRecord>>? _records;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    _userId = widget.repository.currentUserId;
    _records =
        _userId == null ? null : widget.repository.watchRecords(_userId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التقارير الصحية')),
      body: _records == null
          ? _buildEmptyState()
          : StreamBuilder<List<HealthRecord>>(
              stream: _records,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error!);
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final records = snapshot.data ?? const <HealthRecord>[];
                if (records.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) =>
                      _buildRecordCard(records[index]),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() => const Center(
        child: Text('لا توجد سجلات صحية'),
      );

  Widget _buildErrorState(Object error) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('تعذر تحميل التقارير: $error'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(_loadRecords);
              },
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );

  Widget _buildRecordCard(HealthRecord record) {
    final date = record.createdAt?.toLocal().toString() ?? 'غير متاح';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text('تاريخ السجل: $date'),
        subtitle: Text(
          'الخطوات: ${record.steps}\n'
          'النوم: ${record.sleep} ساعات\n'
          'السعرات الحرارية: ${record.calories}\n'
          'نبض القلب: ${record.heartRate}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
