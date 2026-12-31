import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final items = [...app.uploadedPDFs, ...app.uploadedVideos].where((e) => app.isDownloaded(e['id']?.toString() ?? '')).toList();
    return Scaffold(appBar: AppBar(title: Text(app.t('downloads'))), body: items.isEmpty ? Center(child: Text(app.t('no_content'))) : ListView(children: items.map((e) => ListTile(leading: Icon(e['link'] == null ? Icons.picture_as_pdf : Icons.video_library), title: Text(e['title'] ?? 'Saved item'), subtitle: const Text('Available in local demo library • Offline'), trailing: const Icon(Icons.check_circle, color: Colors.green))).toList()));
  }
}
