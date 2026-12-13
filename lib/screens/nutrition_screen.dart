import 'package:material_ui/material_ui.dart';
import 'package:personal_health_tracker/models/nutrition_entry.dart';
import 'package:personal_health_tracker/services/nutrition_repository.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key, this.repository});

  final NutritionRepository? repository;

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  late final NutritionRepository _repository;
  String? _userId;
  Stream<List<NutritionEntry>>? _entriesStream;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? FirebaseNutritionRepository();
    _userId = _repository.currentUserId;
    if (_userId case final userId?) {
      _entriesStream = _repository.watchEntries(userId);
    }
  }

  void _reload() {
    final userId = _userId;
    if (userId == null) return;
    setState(() {
      _entriesStream = _repository.watchEntries(userId);
    });
  }

  Future<void> _performMutation(
    Future<void> Function(String userId) operation,
    String failureMessage,
  ) async {
    final userId = _userId;
    if (userId == null) return;

    try {
      await operation(userId);
      if (!mounted) return;
      _reload();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$failureMessage: $error')),
      );
    }
  }

  Future<void> _showAddEntryDialog() async {
    final formKey = GlobalKey<FormState>();
    var name = '';
    var calories = 0;
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة وجبة أو عنصر غذائي'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('nutrition-name'),
                initialValue: name,
                decoration: const InputDecoration(labelText: 'اسم الوجبة'),
                onSaved: (value) => name = value!.trim(),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'أدخل اسم الوجبة'
                    : null,
              ),
              TextFormField(
                key: const ValueKey('nutrition-calories'),
                initialValue: '',
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'السعرات الحرارية',
                ),
                onSaved: (value) => calories = int.parse(value!),
                validator: (value) {
                  final calories = int.tryParse(value ?? '');
                  if (calories == null || calories < 0) {
                    return 'أدخل عددًا صحيحًا غير سالب';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              formKey.currentState!.save();
              Navigator.pop(
                dialogContext,
                (name, calories),
              );
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result == null || _userId == null || !mounted) return;
    await _performMutation((userId) async {
      await _repository.addEntry(
        userId,
        name: result.$1,
        calories: result.$2,
      );
    }, 'تعذرت إضافة سجل التغذية');
  }

  Future<void> _confirmDelete(NutritionEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف سجل التغذية؟'),
        content: Text('سيتم حذف "${entry.name}" نهائيًا.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _performMutation(
      (userId) => _repository.deleteEntry(userId, entry.id),
      'تعذر حذف سجل التغذية',
    );
  }

  int _todayCalories(List<NutritionEntry> entries) {
    final now = DateTime.now();
    return entries.where((entry) {
      final createdAt = entry.createdAt?.toLocal();
      return createdAt != null &&
          createdAt.year == now.year &&
          createdAt.month == now.month &&
          createdAt.day == now.day;
    }).fold(0, (total, entry) => total + entry.calories);
  }

  @override
  Widget build(BuildContext context) {
    final userId = _userId;
    return Scaffold(
      appBar: AppBar(title: const Text('التغذية')),
      body: userId == null
          ? const Center(
              child: Text('يرجى تسجيل الدخول لعرض سجلات التغذية.'),
            )
          : StreamBuilder<List<NutritionEntry>>(
              stream: _entriesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _NutritionLoadError(onRetry: _reload);
                }

                final entries = snapshot.data ?? const <NutritionEntry>[];
                return Column(
                  children: [
                    Card(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: ListTile(
                        leading: const Icon(
                          Icons.local_fire_department,
                          color: Colors.deepOrange,
                        ),
                        title: const Text('إجمالي سعرات اليوم'),
                        subtitle: Text('${_todayCalories(entries)} سعرة'),
                      ),
                    ),
                    Expanded(
                      child: entries.isEmpty
                          ? const Center(child: Text('لا توجد سجلات تغذية'))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: entries.length,
                              itemBuilder: (context, index) {
                                final entry = entries[index];
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.restaurant_menu,
                                      color: Colors.deepOrange,
                                    ),
                                    title: Text(entry.name),
                                    subtitle: Text(
                                      '${entry.calories} سعرة'
                                      '${entry.createdAt == null ? '' : ' • ${entry.createdAt!.toLocal()}'}',
                                    ),
                                    trailing: IconButton(
                                      tooltip: 'حذف وجبة',
                                      onPressed: () => _confirmDelete(entry),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: userId == null
          ? null
          : FloatingActionButton(
              tooltip: 'إضافة وجبة',
              onPressed: _showAddEntryDialog,
              child: const Icon(Icons.add),
            ),
    );
  }
}

class _NutritionLoadError extends StatelessWidget {
  const _NutritionLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'تعذر تحميل سجلات التغذية. تحقق من الاتصال والصلاحيات.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                  onPressed: onRetry, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
}
