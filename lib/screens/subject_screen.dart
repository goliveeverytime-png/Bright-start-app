import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../data/app_data.dart';
import 'chapter_screen.dart';

class SubjectScreen extends StatelessWidget {
  final int grade;
  const SubjectScreen({super.key, required this.grade});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final subjects = AppData.subjectData(app.board, grade, app.stream);
    return Scaffold(
      appBar: AppBar(title: Text('Class $grade • ${app.t('subjects')}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('${app.board}  •  ${app.stream}', style: TextStyle(color: Theme.of(context).hintColor)),
        const SizedBox(height: 12),
        ...subjects.map((subject) => Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(backgroundColor: const Color(0xFF4A2C82).withOpacity(.14), child: Icon(_icon(subject.icon), color: const Color(0xFF8D6AC1))),
          title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${subject.pdfCount} PDFs  •  ${subject.videoCount} videos'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterScreen(grade: grade, subject: subject))),
        ))),
      ]),
    );
  }
  IconData _icon(String name) {
    switch (name) {
      case 'calculate': return Icons.calculate_outlined;
      case 'science': return Icons.science_outlined;
      case 'public': return Icons.public;
      case 'menu_book': return Icons.menu_book_outlined;
      case 'trending_up': return Icons.trending_up;
      default: return Icons.school_outlined;
    }
  }
}
