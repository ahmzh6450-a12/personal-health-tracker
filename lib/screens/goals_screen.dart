import 'package:material_ui/material_ui.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  static const _goals = [
    ('الخطوات', '10,000 خطوة يوميًا'),
    ('السعرات', '2,000 سعرة يوميًا'),
    ('النوم', '8 ساعات كل ليلة'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأهداف الصحية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('أهداف مقترحة قابلة للتعديل حسب احتياجك.'),
          for (final (goal, target) in _goals)
            Card(
              child: ListTile(
                leading: const Icon(Icons.flag, color: Colors.blue),
                title: Text(goal),
                subtitle: Text(target),
              ),
            ),
        ],
      ),
    );
  }
}
