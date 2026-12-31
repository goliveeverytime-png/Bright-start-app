import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final all = [...app.uploadedPDFs, ...app.uploadedVideos, ...app.uploadedTests];
    final items = all.where((e) => app.isBookmarked(e['id']?.toString() ?? e['title'].toString())).toList();
    return Scaffold(appBar: AppBar(title: Text(app.t('saved'))), body: items.isEmpty ? Center(child: Text(app.t('no_content'))) : ListView(children: items.map((e) => ListTile(leading: const Icon(Icons.star, color: Colors.amber), title: Text(e['title'] ?? 'Saved item'), subtitle: Text('${e['subject'] ?? ''} • ${e['chapter'] ?? e['kind'] ?? ''}'), trailing: IconButton(icon: const Icon(Icons.star), onPressed: () => app.toggleBookmark(e['id']?.toString() ?? e['title'].toString())))).toList()));
  }
}
