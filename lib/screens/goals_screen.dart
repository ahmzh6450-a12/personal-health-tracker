import 'package:material_ui/material_ui.dart';
import 'package:personal_health_tracker/models/health_goal.dart';
import 'package:personal_health_tracker/services/goals_repository.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, this.repository});

  final GoalsRepository? repository;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late final GoalsRepository _repository;
  String? _userId;
  Stream<List<HealthGoal>>? _goalsStream;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? FirebaseGoalsRepository();
    _userId = _repository.currentUserId;
    if (_userId case final userId?) {
      _goalsStream = _repository.watchGoals(userId);
    }
  }

  void _reload() {
    final userId = _userId;
    if (userId == null) return;
    setState(() {
      _goalsStream = _repository.watchGoals(userId);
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

  Future<void> _showGoalForm({HealthGoal? goal}) async {
    final formKey = GlobalKey<FormState>();
    var title = goal?.title ?? '';
    var target = goal?.target ?? 0;
    var unit = goal?.unit ?? '';

    final result = await showDialog<(String, int, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(goal == null ? 'إضافة هدف' : 'تعديل الهدف'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('goal-title'),
                initialValue: title,
                decoration: const InputDecoration(labelText: 'اسم الهدف'),
                onSaved: (value) => title = value!.trim(),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'أدخل اسم الهدف'
                    : null,
              ),
              TextFormField(
                key: const ValueKey('goal-target'),
                initialValue: goal?.target.toString() ?? '',
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'المستهدف'),
                onSaved: (value) => target = int.parse(value!),
                validator: (value) {
                  final target = int.tryParse(value ?? '');
                  if (target == null || target <= 0) {
                    return 'أدخل عددًا صحيحًا أكبر من صفر';
                  }
                  if (goal != null && target < goal.progress) {
                    return 'لا يمكن أن يكون المستهدف أقل من التقدم الحالي';
                  }
                  return null;
                },
              ),
              TextFormField(
                key: const ValueKey('goal-unit'),
                initialValue: unit,
                decoration: const InputDecoration(labelText: 'الوحدة'),
                onSaved: (value) => unit = value!.trim(),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'أدخل وحدة القياس'
                    : null,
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
                (title, target, unit),
              );
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    final userId = _userId;
    if (result == null || userId == null || !mounted) return;
    await _performMutation((uid) async {
      if (goal == null) {
        await _repository.addGoal(
          uid,
          title: result.$1,
          target: result.$2,
          unit: result.$3,
        );
      } else {
        await _repository.updateGoal(
          uid,
          goal.id,
          title: result.$1,
          target: result.$2,
          unit: result.$3,
        );
      }
    }, goal == null ? 'تعذر حفظ الهدف' : 'تعذر تعديل الهدف');
  }

  Future<void> _showProgressForm(HealthGoal goal) async {
    final formKey = GlobalKey<FormState>();
    var savedProgress = goal.progress;
    final progress = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تحديث التقدم'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: TextFormField(
            key: const ValueKey('goal-progress'),
            initialValue: goal.progress.toString(),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'التقدم الحالي (الحد الأقصى ${goal.target})',
            ),
            onSaved: (value) => savedProgress = int.parse(value!),
            validator: (value) {
              final parsed = int.tryParse(value ?? '');
              if (parsed == null || parsed < 0 || parsed > goal.target) {
                return 'أدخل عددًا بين صفر و${goal.target}';
              }
              return null;
            },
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
              Navigator.pop(dialogContext, savedProgress);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (progress == null || !mounted) return;
    await _performMutation(
      (userId) => _repository.updateGoalProgress(
        userId,
        goal.id,
        progress: progress,
        isCompleted: progress == goal.target,
      ),
      'تعذر تحديث التقدم',
    );
  }

  Future<void> _toggleCompletion(HealthGoal goal) async {
    final isCompleted = !goal.isCompleted;
    await _performMutation(
      (userId) => _repository.updateGoalProgress(
        userId,
        goal.id,
        progress: isCompleted ? goal.target : goal.progress,
        isCompleted: isCompleted,
      ),
      'تعذر تحديث حالة الهدف',
    );
  }

  Future<void> _confirmDelete(HealthGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الهدف؟'),
        content: Text('سيتم حذف "${goal.title}" نهائيًا.'),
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
      (userId) => _repository.deleteGoal(userId, goal.id),
      'تعذر حذف الهدف',
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = _userId;
    return Scaffold(
      appBar: AppBar(title: const Text('الأهداف الصحية')),
      body: userId == null
          ? const Center(child: Text('يرجى تسجيل الدخول لعرض أهدافك.'))
          : StreamBuilder<List<HealthGoal>>(
              stream: _goalsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _LoadError(
                    message: 'تعذر تحميل الأهداف. تحقق من الاتصال والصلاحيات.',
                    onRetry: _reload,
                  );
                }

                final goals = snapshot.data ?? const <HealthGoal>[];
                if (goals.isEmpty) {
                  return const Center(child: Text('لا توجد أهداف بعد'));
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final goal in goals)
                      _GoalCard(
                        goal: goal,
                        onEdit: () => _showGoalForm(goal: goal),
                        onProgress: () => _showProgressForm(goal),
                        onToggleCompletion: () => _toggleCompletion(goal),
                        onDelete: () => _confirmDelete(goal),
                      ),
                  ],
                );
              },
            ),
      floatingActionButton: userId == null
          ? null
          : FloatingActionButton(
              tooltip: 'إضافة هدف',
              onPressed: _showGoalForm,
              child: const Icon(Icons.add),
            ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onProgress,
    required this.onToggleCompletion,
    required this.onDelete,
  });

  final HealthGoal goal;
  final VoidCallback onEdit;
  final VoidCallback onProgress;
  final VoidCallback onToggleCompletion;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final progressFraction = (goal.progress / goal.target).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.flag, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    goal.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(goal.isCompleted ? 'مكتمل' : 'قيد التقدم'),
              ],
            ),
            const SizedBox(height: 8),
            Text('التقدم: ${goal.progress} / ${goal.target} ${goal.unit}'),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progressFraction),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                IconButton(
                  tooltip: 'تعديل الهدف',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  tooltip: 'تحديث التقدم',
                  onPressed: onProgress,
                  icon: const Icon(Icons.trending_up),
                ),
                IconButton(
                  tooltip: goal.isCompleted ? 'إعادة فتح الهدف' : 'إتمام الهدف',
                  onPressed: onToggleCompletion,
                  icon: Icon(
                    goal.isCompleted ? Icons.refresh : Icons.check_circle,
                  ),
                ),
                IconButton(
                  tooltip: 'حذف الهدف',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                  onPressed: onRetry, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
}
