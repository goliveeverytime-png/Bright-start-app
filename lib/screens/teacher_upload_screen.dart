import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../data/app_data.dart';

class TeacherUploadScreen extends StatefulWidget {
  const TeacherUploadScreen({super.key});
  @override
  State<TeacherUploadScreen> createState() => _TeacherUploadScreenState();
}
class _TeacherUploadScreenState extends State<TeacherUploadScreen> {
  int grade = 6;
  String subject = 'Hindi', chapter = 'Chapter 1', type = 'PDF', kind = 'Chapter Wise';
  final title = TextEditingController(), description = TextEditingController(), link = TextEditingController(), duration = TextEditingController(text: '20 min'), qCount = TextEditingController(text: '3'), minutes = TextEditingController(text: '10'), marks = TextEditingController(text: '3');
  final questions = <Map<String, dynamic>>[];
  @override
  void dispose() { title.dispose(); description.dispose(); link.dispose(); duration.dispose(); qCount.dispose(); minutes.dispose(); marks.dispose(); super.dispose(); }
  List<String> get subjects => AppData.subjectsFor(context.read<AppProvider>().board, grade, context.read<AppProvider>().stream);
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.role != 'Teacher') return Scaffold(appBar: AppBar(title: const Text('Teacher Upload')), body: Center(child: Text('This section is available to teachers only.')));
    final currentSubjects = AppData.subjectsFor(app.board, grade, app.stream);
    if (!currentSubjects.contains(subject)) subject = currentSubjects.first;
    return Scaffold(appBar: AppBar(title: const Text('Teacher Power • Upload')), body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Choose content location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 12),
      DropdownButtonFormField<int>(value: grade, decoration: const InputDecoration(labelText: 'Class', border: OutlineInputBorder()), items: List.generate(7, (i) => DropdownMenuItem(value: i + 6, child: Text('Class ${i + 6}'))).toList(), onChanged: (v) => setState(() { grade = v!; subject = AppData.subjectsFor(app.board, grade, app.stream).first; })),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: subject, decoration: const InputDecoration(labelText: 'Subject', border: OutlineInputBorder()), items: currentSubjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => subject = v!)),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: chapter, decoration: const InputDecoration(labelText: 'Chapter', border: OutlineInputBorder()), items: List.generate(5, (i) => DropdownMenuItem(value: 'Chapter ${i + 1}', child: Text('Chapter ${i + 1}'))).toList(), onChanged: (v) => setState(() => chapter = v!)),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'Content type', border: OutlineInputBorder()), items: ['PDF', 'Video', 'Test'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => type = v!)),
      const SizedBox(height: 16),
      if (type == 'PDF') ...[
        _field(title, 'PDF file name / title'),
        _field(description, 'Description'),
        OutlinedButton.icon(onPressed: () async { final result = await showDialog<String>(context: context, builder: (ctx) { final c = TextEditingController(text: 'chapter_notes.pdf'); return AlertDialog(title: const Text('Demo local file'), content: TextField(controller: c, decoration: const InputDecoration(labelText: 'File name')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Use file'))]); }); if (result != null) title.text = result; }, icon: const Icon(Icons.attach_file), label: const Text('Choose local file (demo)')),
      ] else if (type == 'Video') ...[
        _field(title, 'Video title'), _field(link, 'Video link or local file name'), _field(duration, 'Duration'),
      ] else ...[
        _field(title, 'Test name'),
        _field(qCount, 'Total questions', number: true),
        _field(minutes, 'Time in minutes', number: true),
        _field(marks, 'Marks per question', number: true),
        DropdownButtonFormField<String>(value: kind, decoration: const InputDecoration(labelText: 'Test category', border: OutlineInputBorder()), items: ['Chapter Wise', 'Full Syllabus', 'Previous Year'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => kind = v!)),
        const SizedBox(height: 12),
        ...questions.asMap().entries.map((entry) => Card(child: ListTile(title: Text('Question ${entry.key + 1}: ${entry.value['q']}'), subtitle: Text('Correct: ${entry.value['options'][entry.value['correct']]}')))),
        OutlinedButton.icon(onPressed: _addQuestion, icon: const Icon(Icons.add), label: const Text('Add question with 4 options')),
        Text('Added ${questions.length} questions', style: const TextStyle(color: Colors.grey)),
      ],
      const SizedBox(height: 18),
      FilledButton.icon(onPressed: _upload, icon: const Icon(Icons.cloud_upload), label: const Text('Upload / Publish')),
    ]));
  }
  Widget _field(TextEditingController c, String label, {bool number = false}) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: c, keyboardType: number ? TextInputType.number : TextInputType.text, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder())));
  void _addQuestion() {
    final q = TextEditingController(), a = TextEditingController(), b = TextEditingController(), c = TextEditingController(), d = TextEditingController();
    int correct = 0;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, refresh) {
            return AlertDialog(
              title: const Text('Add question'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: q, decoration: const InputDecoration(labelText: 'Question')),
                    ...[a, b, c, d].asMap().entries.map((e) => TextField(controller: e.value, decoration: InputDecoration(labelText: 'Option ${e.key + 1}'))),
                    DropdownButton<int>(
                      value: correct,
                      items: List.generate(4, (i) => DropdownMenuItem(value: i, child: Text('Correct option ${i + 1}'))),
                      onChanged: (v) => refresh(() => correct = v!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                  onPressed: () {
                    if (q.text.trim().isEmpty || [a, b, c, d].any((e) => e.text.trim().isEmpty)) return;
                    setState(() => questions.add({'q': q.text.trim(), 'options': [a.text.trim(), b.text.trim(), c.text.trim(), d.text.trim()], 'correct': correct, 'explanation': 'Review the chapter notes for this concept.'}));
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _upload() {
    if (title.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a title.'))); return; }
    final app = context.read<AppProvider>();
    final base = {'title': title.text.trim(), 'class': grade, 'subject': subject, 'chapter': chapter, 'description': description.text.trim()};
    if (type == 'PDF') {
      app.addPDF({...base, 'fileName': title.text.trim(), 'pages': 12, 'size': '640 KB'});
    } else if (type == 'Video') {
      app.addVideo({...base, 'link': link.text.trim(), 'duration': duration.text.trim(), 'teacher': app.displayName});
    } else {
      final count = int.tryParse(qCount.text) ?? 3;
      if (questions.length < count) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Add at least $count questions.'))); return; }
      app.addTest({...base, 'kind': kind, 'questions': questions.take(count).toList(), 'minutes': int.tryParse(minutes.text) ?? 10, 'marks': double.tryParse(marks.text) ?? 1, 'totalMarks': count * (double.tryParse(marks.text) ?? 1)});
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload Successful • Content is now available in the app.')));
    title.clear(); description.clear(); link.clear(); setState(() { questions.clear(); });
  }
}
