import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';
import 'test_attempt_screen.dart';

class TestSeriesScreen extends StatefulWidget {
  const TestSeriesScreen({super.key});
  @override
  State<TestSeriesScreen> createState() => _TestSeriesScreenState();
}
class _TestSeriesScreenState extends State<TestSeriesScreen> {
  String filter = 'All';
  final List<Map<String, dynamic>> demo = [
    {'title': 'Science Chapter Practice', 'subject': 'Science', 'kind': 'Chapter Wise', 'questions': 10, 'minutes': 15, 'totalMarks': 10, 'marks': 1},
    {'title': 'Full Syllabus Revision', 'subject': 'General', 'kind': 'Full Syllabus', 'questions': 20, 'minutes': 30, 'totalMarks': 20, 'marks': 1},
    {'title': 'Previous Year Model Paper', 'subject': 'Mixed', 'kind': 'Previous Year', 'questions': 15, 'minutes': 25, 'totalMarks': 15, 'marks': 1},
  ];
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final tests = [...demo, ...app.uploadedTests];
    final visible = filter == 'All' ? tests : tests.where((e) => e['kind'] == filter).toList();
    return Scaffold(appBar: AppBar(title: Text(app.t('test'))), body: Column(children: [
      SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(12), child: Row(children: ['All', 'Chapter Wise', 'Full Syllabus', 'Previous Year'].map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f), selected: filter == f, onSelected: (_) => setState(() => filter = f)))).toList())),
      Expanded(child: visible.isEmpty ? Center(child: Text(app.t('no_content'))) : ListView.builder(padding: const EdgeInsets.all(12), itemCount: visible.length, itemBuilder: (_, i) {
        final test = visible[i];
        final id = test['id']?.toString() ?? test['title'].toString();
        return Card(child: ListTile(isThreeLine: true, leading: const CircleAvatar(child: Icon(Icons.quiz)), title: Text(test['title'] ?? 'Practice Test'), subtitle: Text('${test['subject'] ?? 'General'} • ${test['questions'] ?? 3} Questions\\n${test['minutes'] ?? 10} min • ${test['totalMarks'] ?? 3} marks'), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(icon: Icon(app.isBookmarked(id) ? Icons.star : Icons.star_border, color: gold), onPressed: () => app.toggleBookmark(id)),
          FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TestAttemptScreen(test: test))), child: const Text('Attempt')),
        ])));
      })),
    ]));
  }
}
