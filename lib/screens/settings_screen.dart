import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('الإعدادات'), // عنوان شاشة الإعدادات
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0), // إضافة مسافة داخلية حول المحتوى
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start, // محاذاة المحتوى إلى اليسار
          children: [
            ListTile(
              title: Text('إعدادات التطبيق'), // عنوان الإعداد
              trailing: Icon(Icons.settings), // أيقونة الإعدادات
              onTap: () {
                // الانتقال إلى شاشة إعدادات التطبيق
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          AppSettingsScreen()), // الانتقال إلى شاشة AppSettingsScreen
                );
              },
            ),
            Divider(), // فاصل بين العناصر
            ListTile(
              title: Text('إدارة الحساب'), // عنوان إدارة الحساب
              trailing: Icon(Icons.account_circle), // أيقونة الحساب
              onTap: () {
                // الانتقال إلى شاشة إدارة الحساب
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          AccountManagementScreen()), // الانتقال إلى شاشة إدارة الحساب
                );
              },
            ),
            Divider(), // فاصل بين العناصر
            SwitchListTile(
              title: Text('وضع الليل/النهار'), // عنوان وضع الليل/النهار
              value: themeProvider.isDarkMode,
              onChanged: (value) {
                // تفعيل أو تعطيل وضع الليل
                themeProvider.toggleTheme();
              },
            ),
            Divider(), // فاصل بين العناصر
            ListTile(
              title: Text('الإشعارات'), // عنوان الإشعارات
              trailing: Icon(Icons.notifications), // أيقونة الإشعارات
              onTap: () {
                // الانتقال إلى شاشة إعدادات الإشعارات
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          NotificationSettingsScreen()), // الانتقال إلى شاشة إعدادات الإشعارات
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إعدادات التطبيق'), // عنوان شاشة إعدادات التطبيق
      ),
      body: Center(
        child:
            Text('شاشة إعدادات التطبيق'), // نص يوضح أن هذه شاشة إعدادات التطبيق
      ),
    );
  }
}

// فئة شاشة إدارة الحساب
class AccountManagementScreen extends StatelessWidget {
  const AccountManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إدارة الحساب'), // عنوان شاشة إدارة الحساب
      ),
      body: Center(
        child: Text('شاشة إدارة الحساب'), // نص يوضح أن هذه شاشة إدارة الحساب
      ),
    );
  }
}

// فئة شاشة إعدادات الإشعارات
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إعدادات الإشعارات'), // عنوان شاشة إعدادات الإشعارات
      ),
      body: Center(
        child: Text(
            'شاشة إعدادات الإشعارات'), // نص يوضح أن هذه شاشة إعدادات الإشعارات
      ),
    );
  }
}
