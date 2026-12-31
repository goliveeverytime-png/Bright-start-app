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
    return DefaultTabController(length: 3, child: Scaffold(
      appBar: AppBar(title: Text(subject.name), bottom: const TabBar(tabs: [Tab(text: 'PDF NOTES'), Tab(text: 'VIDEO LECTURES'), Tab(text: 'NCERT BOOK')])),
      floatingActionButton: app.role == 'Teacher' ? FloatingActionButton.extended(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Open Upload tab to publish new material.'))), icon: const Icon(Icons.upload_file), label: const Text('Upload')) : null,
      body: TabBarView(children: [
        ListView(padding: const EdgeInsets.all(14), children: [
          ...subject.chapters.expand((chapter) => List.generate(chapter.pdfCount, (i) {
            final id = 'sample_${grade}_${subject.name}_${chapter.code}_$i';
            return Card(child: ListTile(leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent), title: Text('${chapter.name} • Notes ${i + 1}'), subtitle: Text('${8 + i * 3} pages  •  ${420 + i * 85} KB'), trailing: Wrap(spacing: 0, children: [
              IconButton(icon: Icon(app.isBookmarked(id) ? Icons.star : Icons.star_border, color: gold), onPressed: () => app.toggleBookmark(id)),
              IconButton(icon: Icon(app.isDownloaded(id) ? Icons.check_circle : Icons.download_outlined, color: app.isDownloaded(id) ? Colors.green : null), onPressed: () { app.markDownloaded(id); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloaded for offline demo access.'))); }),
            ]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReaderScreen(title: '${chapter.name} • Notes ${i + 1}', chapter: chapter, subjectName: subject.name, contentId: id))));
          })),
          ...pdfs.map((p) => Card(child: ListTile(leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent), title: Text(p['title'] ?? 'Teacher PDF'), subtitle: Text('${p['chapter']} • ${p['description'] ?? ''}'), trailing: Wrap(children: [
            IconButton(icon: Icon(app.isBookmarked(p['id']) ? Icons.star : Icons.star_border, color: gold), onPressed: () => app.toggleBookmark(p['id'])),
            IconButton(icon: Icon(app.isDownloaded(p['id']) ? Icons.check_circle : Icons.download), onPressed: () => app.markDownloaded(p['id'])),
          ]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReaderScreen(title: p['title'], chapter: subject.chapters.first, subjectName: subject.name, contentId: p['id']))))),
        ]),
        ListView(padding: const EdgeInsets.all(14), children: [
          ...subject.chapters.expand((chapter) => List.generate(chapter.videoCount, (i) {
            final id = 'video_${grade}_${subject.name}_${chapter.code}_$i';
            return Card(clipBehavior: Clip.antiAlias, child: Column(children: [
              Container(height: 116, decoration: const BoxDecoration(gradient: LinearGradient(colors: [navy, purple])), child: const Center(child: Icon(Icons.play_circle_fill, color: gold, size: 52))),
              ListTile(title: Text('${chapter.name} • Lecture ${i + 1}'), subtitle: Text('${18 + i * 4} min  •  ${['Aarav Sir', 'Meera Ma’am', 'Rahul Sir'][i % 3]}'), trailing: Wrap(children: [
                IconButton(icon: Icon(app.isBookmarked(id) ? Icons.star : Icons.star_border, color: gold), onPressed: () => app.toggleBookmark(id)),
                IconButton(icon: Icon(app.isDownloaded(id) ? Icons.check_circle : Icons.download), onPressed: () => app.markDownloaded(id)),
              ]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(title: '${chapter.name} • Lecture ${i + 1}', teacher: 'Aarav Sir', duration: '18:30')))),
            ]));
          })),
          ...videos.map((v) => Card(child: ListTile(leading: const Icon(Icons.video_library), title: Text(v['title'] ?? 'Teacher video'), subtitle: Text('${v['duration'] ?? ''} • ${v['teacher'] ?? 'Teacher'}'), trailing: Wrap(children: [
            IconButton(icon: Icon(app.isBookmarked(v['id']) ? Icons.star : Icons.star_border, color: gold), onPressed: () => app.toggleBookmark(v['id'])),
            IconButton(icon: Icon(app.isDownloaded(v['id']) ? Icons.check_circle : Icons.download), onPressed: () => app.markDownloaded(v['id'])),
          ]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(title: v['title'], teacher: v['teacher'] ?? 'Teacher', duration: v['duration'] ?? '20:00'))))),
        ]),
        ListView(padding: const EdgeInsets.all(20), children: subject.chapters.map((chapter) => Padding(padding: const EdgeInsets.only(bottom: 12), child: StarGradient(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(chapter.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReaderScreen(title: 'NCERT Official Book • ${subject.name}', chapter: chapter, subjectName: subject.name, ncert: true))), icon: const Icon(Icons.menu_book), label: const Text('NCERT Official Book - 1 Click Me Pao'))),
          TextButton.icon(onPressed: () { Clipboard.setData(ClipboardData(text: chapter.ncertUrl)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Official NCERT PDF link copied.'))); }, icon: const Icon(Icons.copy, color: gold), label: const Text('Copy official NCERT PDF link', style: TextStyle(color: gold))),
        ])))).toList()),
      ]),
    ));
  }
}
