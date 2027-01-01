import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../data/app_data.dart';
import '../main.dart';
import 'pdf_reader_screen.dart';
import 'video_player_screen.dart';

class ChapterScreen extends StatelessWidget {
  final int grade;
  final SubjectData subject;
  const ChapterScreen({super.key, required this.grade, required this.subject});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final pdfs = app.uploadedPDFs.where((e) => e['class'] == grade && e['subject'] == subject.name).toList();
    final videos = app.uploadedVideos.where((e) => e['class'] == grade && e['subject'] == subject.name).toList();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(subject.name),
          bottom: const TabBar(tabs: [Tab(text: 'PDF NOTES'), Tab(text: 'VIDEO LECTURES'), Tab(text: 'NCERT BOOK')]),
        ),
        body: TabBarView(children: [
          ListView(padding: const EdgeInsets.all(14), children: [
            for (final chapter in subject.chapters)
              for (int i = 0; i < chapter.pdfCount; i++)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                    title: Text('${chapter.name} - Notes ${i + 1}'),
                    subtitle: Text('${8 + i * 3} pages - ${420 + i * 85} KB'),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReaderScreen(title: '${chapter.name} - Notes ${i + 1}', chapter: chapter, subjectName: subject.name, contentId: 'sample_${grade}_${subject.name}_${chapter.code}_$i'))),
                  ),
                ),
            for (final p in pdfs)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                  title: Text(p['title'] ?? 'Teacher PDF'),
                  subtitle: Text('${p['chapter']} - ${p['description'] ?? ''}'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReaderScreen(title: p['title'], chapter: subject.chapters.first, subjectName: subject.name, contentId: p['id']))),
                ),
              ),
          ]),
          ListView(padding: const EdgeInsets.all(14), children: [
            for (final chapter in subject.chapters)
              for (int i = 0; i < chapter.videoCount; i++)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.video_library),
                    title: Text('${chapter.name} - Lecture ${i + 1}'),
                    subtitle: Text('${18 + i * 4} min'),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(title: '${chapter.name} - Lecture ${i + 1}', teacher: 'Aarav Sir', duration: '18:30'))),
                  ),
                ),
            for (final v in videos)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.video_library),
                  title: Text(v['title'] ?? 'Teacher video'),
                  subtitle: Text('${v['duration'] ?? ''} - ${v['teacher'] ?? 'Teacher'}'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(title: v['title'], teacher: v['teacher'] ?? 'Teacher', duration: v['duration'] ?? '20:00'))),
                ),
              ),
          ]),
          ListView(padding: const EdgeInsets.all(20), children: [
            for (final chapter in subject.chapters)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StarGradient(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(chapter.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReaderScreen(title: 'NCERT Official Book - ${subject.name}', chapter: chapter, subjectName: subject.name, ncert: true))),
                          icon: const Icon(Icons.menu_book),
                          label: const Text('NCERT Official Book - 1 Click Me Pao'),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () { Clipboard.setData(ClipboardData(text: chapter.ncertUrl)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Official NCERT PDF link copied.'))); },
                        icon: const Icon(Icons.copy, color: gold),
                        label: const Text('Copy official NCERT PDF link', style: TextStyle(color: gold)),
                      ),
                    ],
                  ),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}
