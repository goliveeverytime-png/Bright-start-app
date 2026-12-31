import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(appBar: AppBar(title: Text(app.t('notifications'))), body: app.notifications.isEmpty ? Center(child: Text(app.t('no_content'))) : ListView(children: app.notifications.map((n) => ListTile(leading: const CircleAvatar(child: Icon(Icons.notifications)), title: Text(n['title'] ?? 'Notification'), subtitle: Text(n['body'] ?? ''), trailing: const Icon(Icons.chevron_right))).toList()));
  }
}
