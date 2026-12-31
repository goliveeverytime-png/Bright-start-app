import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class DoubtScreen extends StatefulWidget {
  const DoubtScreen({super.key});
  @override
  State<DoubtScreen> createState() => _DoubtScreenState();
}
class _DoubtScreenState extends State<DoubtScreen> {
  final controller = TextEditingController();
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(appBar: AppBar(title: Text(app.t('doubts'))), body: Column(children: [
      Expanded(child: app.doubts.isEmpty ? Center(child: Text(app.t('no_content'))) : ListView.builder(itemCount: app.doubts.length, itemBuilder: (_, i) { final d = app.doubts[i]; return Card(margin: const EdgeInsets.all(8), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('You: ${d['question']}', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text((d['answer'] as String).isEmpty ? 'Teacher reply pending' : 'Teacher: ${d['answer']}'), if (app.role == 'Teacher') TextButton(onPressed: () { final c = TextEditingController(); showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Reply to doubt'), content: TextField(controller: c), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () { app.answerDoubt(i, c.text); Navigator.pop(ctx); }, child: const Text('Send reply'))])); }, child: const Text('Reply'))]))); })),
      if (app.role == 'Student') SafeArea(child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Write your doubt', border: OutlineInputBorder()))), IconButton(onPressed: () { if (controller.text.trim().isNotEmpty) { app.addDoubt(controller.text.trim()); controller.clear(); } }, icon: const Icon(Icons.send))]))),
    ]));
  }
}
