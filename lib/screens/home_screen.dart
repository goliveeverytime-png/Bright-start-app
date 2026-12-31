import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../data/app_data.dart';
import '../main.dart';
import 'subject_screen.dart';
import 'test_series_screen.dart';
import 'teacher_upload_screen.dart';
import 'account_screen.dart';
import 'pdf_reader_screen.dart';
import '../navigation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int nav = 0;
  String query = '';
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final grades = app.selectedClasses;
    final filtered = grades.where((g) => 'class $g'.contains(query.toLowerCase()) || AppData.subjectsFor(app.board, g, app.stream).any((s) => s.toLowerCase().contains(query.toLowerCase()))).toList();
    final tabs = <Widget>[
      _homeContent(context, app, filtered),
      const TestSeriesScreen(),
      if (app.role == 'Teacher') const TeacherUploadScreen(),
      const AccountScreen(),
    ];
    final destinations = <NavigationDestination>[
      NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: app.t('home')),
      NavigationDestination(icon: const Icon(Icons.quiz_outlined), label: app.t('test')),
      if (app.role == 'Teacher') NavigationDestination(icon: const Icon(Icons.upload_file), label: app.t('upload')),
      NavigationDestination(icon: const Icon(Icons.person_outline), label: app.t('account')),
    ];
    if (nav >= tabs.length) nav = 0;
    return Scaffold(
      appBar: nav == 0 ? AppBar(title: const Text('BRIGHT STAR', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)), actions: [
        IconButton(tooltip: 'Notifications', onPressed: () => Navigator.push(context, starRoute(const _NotificationShortcut())), icon: const Icon(Icons.notifications_none)),
        IconButton(tooltip: 'Toggle dark mode', onPressed: app.toggleDark, icon: Icon(app.isDark ? Icons.light_mode : Icons.dark_mode)),
      ]) : null,
      body: IndexedStack(index: nav, children: tabs),
      bottomNavigationBar: NavigationBar(selectedIndex: nav, onDestinationSelected: (v) => setState(() => nav = v), destinations: destinations),
      floatingActionButton: app.isCalculatorOpen ? null : null,
    );
  }
  Widget _homeContent(BuildContext context, AppProvider app, List<int> filtered) => ListView(padding: const EdgeInsets.all(18), children: [
    if (!app.isOnline) Container(padding: const EdgeInsets.all(9), margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.orange.withOpacity(.15), borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.wifi_off, size: 17), const SizedBox(width: 8), Text(app.t('offline'))])),
    StarGradient(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${app.t('welcome')} 👋', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text('${app.board}  •  ${filtered.isEmpty ? 'No class selected' : filtered.map((e) => 'Class $e').join(', ')}', style: const TextStyle(color: gold, fontWeight: FontWeight.w600)),
      Text('${app.role}  •  ${app.phone}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ])),
    const SizedBox(height: 16),
    TextField(onChanged: (v) => setState(() => query = v), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: app.t('search'), filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
    if (query.trim().isNotEmpty) ...[
      const SizedBox(height: 8),
      ..._searchResults(app, query).take(8).map((s) => Card(child: ListTile(leading: const Icon(Icons.search), title: Text(s), subtitle: const Text('Tap to open class subjects'), onTap: () { final match = RegExp(r'Class (\\d+)').firstMatch(s); if (match != null) Navigator.push(context, starRoute(SubjectScreen(grade: int.parse(match.group(1)!)))); }))),
    ],
    const SizedBox(height: 18),
    InkWell(onTap: () => setState(() => nav = 1), borderRadius: BorderRadius.circular(22), child: Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFFE8D5A3), Color(0xFFB88B45)]), boxShadow: [BoxShadow(color: gold.withOpacity(.2), blurRadius: 18, offset: const Offset(0, 7))]), child: const Row(children: [Icon(Icons.emoji_events, color: navy, size: 34), SizedBox(width: 16), Expanded(child: Text('TEST SERIES', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 1))), Icon(Icons.arrow_forward_rounded, color: navy)]))),
    const SizedBox(height: 22),
    Row(children: [const Text('YOUR CLASSROOM', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)), const Spacer(), Text('${filtered.length} classes', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]),
    const SizedBox(height: 12),
    if (filtered.isEmpty) Padding(padding: const EdgeInsets.all(20), child: Text(app.t('no_content'))),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: filtered.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.12), itemBuilder: (context, i) {
      final grade = filtered[i];
      final subjects = AppData.subjectsFor(app.board, grade, app.stream);
      final progress = subjects.isEmpty ? 0 : (subjects.map((s) => app.progress[s] ?? 0).fold<int>(0, (a,b) => a+b) / subjects.length).round();
      final gradients = [[const Color(0xFF273B78), const Color(0xFF7156A8)], [const Color(0xFF174C59), const Color(0xFF528C91)], [const Color(0xFF553D76), const Color(0xFF9A6B9C)], [const Color(0xFF31516F), const Color(0xFF5C83A6)]];
      return InkWell(onTap: () => Navigator.push(context, starRoute(SubjectScreen(grade: grade))), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradients[i % gradients.length]), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.1), blurRadius: 12, offset: const Offset(0, 5))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.auto_awesome, color: gold), const Spacer(), Text('CLASS $grade', style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text('${subjects.length} subjects', style: const TextStyle(color: Colors.white70, fontSize: 12)), const SizedBox(height: 8), LinearProgressIndicator(value: progress / 100, backgroundColor: Colors.white24, color: gold, minHeight: 4), Text('$progress% complete', style: const TextStyle(color: Colors.white70, fontSize: 10)), const Align(alignment: Alignment.bottomRight, child: Icon(Icons.arrow_forward, color: gold)),
      ])));
    }),
  ]);
  List<String> _searchResults(AppProvider app, String query) {
    final q = query.toLowerCase();
    final out = <String>[];
    for (final grade in app.selectedClasses) {
      final subjects = AppData.subjectData(app.board, grade, app.stream);
      for (final subject in subjects) {
        if (subject.name.toLowerCase().contains(q)) out.add('${subject.name} • Class $grade');
        for (final chapter in subject.chapters) {
          if (chapter.name.toLowerCase().contains(q)) out.add('${chapter.name} • Class $grade');
        }
      }
    }
    for (final p in app.uploadedPDFs) { if ((p['title'] ?? '').toString().toLowerCase().contains(q)) out.add('${p['title']} • Class ${p['class']}'); }
    return out;
  }
}
class _NotificationShortcut extends StatelessWidget {
  const _NotificationShortcut();
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Notifications')), body: Consumer<AppProvider>(builder: (_, app, __) => app.notifications.isEmpty ? Center(child: Text(app.t('no_content'))) : ListView(children: app.notifications.map((n) => ListTile(leading: const Icon(Icons.notifications), title: Text(n['title'] ?? ''), subtitle: Text(n['body'] ?? ''))).toList())));
  }
}
