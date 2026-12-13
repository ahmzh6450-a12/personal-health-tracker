import 'package:material_ui/material_ui.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  static const _meals = [
    ('الإفطار', '500 سعرة تقريبًا'),
    ('الغداء', '700 سعرة تقريبًا'),
    ('العشاء', '600 سعرة تقريبًا'),
    ('وجبات خفيفة', '200 سعرة تقريبًا'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التغذية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('أمثلة تقديرية وليست خطة غذائية شخصية.'),
          for (final (meal, calories) in _meals)
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.restaurant_menu,
                  color: Colors.deepOrange,
                ),
                title: Text(meal),
                subtitle: Text(calories),
              ),
            ),
        ],
      ),
    );
  }
}
