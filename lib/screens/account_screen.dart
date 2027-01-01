import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';
import 'downloads_screen.dart';
import 'saved_screen.dart';
import 'doubt_screen.dart';
import 'notification_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(appBar: AppBar(title: Text(app.t('account'))), body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [navy, purple])), child: Row(children: [
        const CircleAvatar(radius: 28, backgroundColor: gold, child: Icon(Icons.person, color: navy, size: 30)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(app.displayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), Text('${app.phone} • ${app.role}', style: const TextStyle(color: Colors.white70)), Text('${app.board} • ${app.selectedClasses.map((e) => 'Class $e').join(', ')}', style: const TextStyle(color: gold, fontSize: 12))])),
        IconButton(onPressed: () => _editProfile(context), icon: const Icon(Icons.edit, color: gold)),
      ])),
      const SizedBox(height: 16),
      const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      SwitchListTile(title: const Text('Dark mode'), value: app.isDark, onChanged: (_) => app.toggleDark()),
      SwitchListTile(title: const Text('Reading mode'), value: app.isReadingMode, onChanged: (_) => app.toggleReadingMode()),
      ListTile(leading: const Icon(Icons.language), title: const Text('Language'), subtitle: Text(app.language), onTap: () => _language(context)),
      const Divider(),
      const Text('Learning tools', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      ListTile(leading: const Icon(Icons.folder_open), title: const Text('My Phone Files'), subtitle: const Text('Demo PDFs, photos and videos'), onTap: () => _phoneFiles(context)),
      ListTile(leading: const Icon(Icons.calculate), title: const Text('Floating Calculator'), onTap: () { app.toggleCalculator(); showDialog(context: context, barrierDismissible: false, builder: (_) => const _CalculatorDialog()); }),
      ListTile(leading: const Icon(Icons.download), title: Text(app.t('downloads')), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadsScreen()))),
      ListTile(leading: const Icon(Icons.star), title: Text(app.t('saved')), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedScreen()))),
      ListTile(leading: const Icon(Icons.help_outline), title: Text(app.t('doubts')), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoubtScreen()))),
      ListTile(leading: const Icon(Icons.notifications_outlined), title: Text(app.t('notifications')), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()))),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () async { await app.save(); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo logout: your saved learning data is kept on this device.'))); }, icon: const Icon(Icons.logout), label: Text(app.t('logout'))),
    ]));
  }

  void _language(BuildContext context) {
    final app = context.read<AppProvider>();
    showModalBottomSheet(context: context, builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: ['English','Hindi','Bangla'].map((l) => ListTile(title: Text(l), trailing: app.language == l ? const Icon(Icons.check) : null, onTap: () { app.setLanguage(l); Navigator.pop(context); })).toList()));
  }
  void _editProfile(BuildContext context) {
    final app = context.read<AppProvider>();
    String board = app.board;
    String stream = app.stream;
    final name = TextEditingController(text: app.displayName);
    final selected = app.selectedClasses.toSet();
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(title: const Text('Edit profile'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
      DropdownButtonFormField<String>(value: board, decoration: const InputDecoration(labelText: 'Board'), items: ['CBSE','UP Board'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => refresh(() => board = v!)),
      if (board == 'CBSE') DropdownButtonFormField<String>(value: stream, decoration: const InputDecoration(labelText: 'Stream'), items: ['Science','Commerce','Arts'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => refresh(() => stream = v!)),
      const SizedBox(height: 10),
      Wrap(children: List.generate(7, (i) { final g = i + 6; return FilterChip(label: Text('$g'), selected: selected.contains(g), onSelected: (v) => refresh(() { if (app.role == 'Student') selected..clear()..add(g); else if (v) selected.add(g); else selected.remove(g); })); })),
    ])), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () { app.setDisplayName(name.text); app.setBoard(board); app.setStream(stream); for (final c in app.selectedClasses.toList()) { if (!selected.contains(c)) app.toggleClass(c); } for (final c in selected) { if (!app.selectedClasses.contains(c)) app.toggleClass(c); } Navigator.pop(ctx); }, child: const Text('Save'))])));
  }
  void _phoneFiles(BuildContext context) { showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('My Phone Files • Demo'), content: SizedBox(width: 320, child: ListView(shrinkWrap: true, children: [
      for (final item in [('📄','Class_Notes.pdf','PDF'),('🖼️','Science_Diagram.jpg','Photo'),('🎬','Lecture_01.mp4','Video')])
        ListTile(leading: Text(item.$1, style: const TextStyle(fontSize: 22)), title: Text(item.$2), subtitle: Text(item.$3), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => _LocalPreview(title: item.$2, kind: item.$3))); }),
    ])), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))]));
  }
}

class _LocalPreview extends StatelessWidget {
  final String title, kind;
  const _LocalPreview({required this.title, required this.kind});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(kind == 'PDF' ? Icons.picture_as_pdf : kind == 'Photo' ? Icons.image : Icons.video_library, size: 70, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(height: 12),
            Text('$kind preview • Demo phone storage item'),
          ],
        ),
      ),
    );
  }
}

class _CalculatorDialog extends StatefulWidget {
  const _CalculatorDialog();
  @override
  State<_CalculatorDialog> createState() => _CalculatorDialogState();
}
class _CalculatorDialogState extends State<_CalculatorDialog> {
  String display = '0';
  double? first;
  String op = '';
  void tap(String v) {
    setState(() {
      if (v == 'C') { display = '0'; first = null; op = ''; }
      else if (['+','−','×','÷'].contains(v)) { first = double.tryParse(display) ?? 0; op = v; display = '0'; }
      else if (v == '=') { final b = double.tryParse(display) ?? 0; final a = first ?? 0; final result = op == '+' ? a+b : op == '−' ? a-b : op == '×' ? a*b : op == '÷' && b != 0 ? a/b : 0; display = result.toStringAsPrecision(8).replaceAll(RegExp(r'\.?0+$'), ''); }
      else { display = display == '0' ? v : '$display$v'; }
    });
  }
  @override
  Widget build(BuildContext context) => Dialog(child: SizedBox(width: 300, child: Column(mainAxisSize: MainAxisSize.min, children: [
    GestureDetector(onPanUpdate: (_) {}, child: Container(padding: const EdgeInsets.all(10), color: Theme.of(context).colorScheme.surfaceContainerHighest, child: Row(children: [const Icon(Icons.drag_indicator), const Text('Floating calculator', style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), IconButton(onPressed: () { context.read<AppProvider>().toggleCalculator(); Navigator.pop(context); }, icon: const Icon(Icons.close))]))),
    Padding(padding: const EdgeInsets.all(14), child: Align(alignment: Alignment.centerRight, child: Text(display, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)))),
    for (final row in [['7','8','9','÷'],['4','5','6','×'],['1','2','3','−'],['C','0','=','+']])
      Row(children: row.map((v) => Expanded(child: Padding(padding: const EdgeInsets.all(3), child: FilledButton(onPressed: () => tap(v), child: Text(v, style: const TextStyle(fontSize: 18)))))).toList()),
    const SizedBox(height: 10),
  ])));
}
