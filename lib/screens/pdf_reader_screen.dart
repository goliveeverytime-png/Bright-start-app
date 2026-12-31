import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../data/app_data.dart';
import '../main.dart';

class PdfReaderScreen extends StatefulWidget {
  final String title;
  final ChapterData chapter;
  final String subjectName;
  final bool ncert;
  final String? contentId;
  const PdfReaderScreen({super.key, required this.title, required this.chapter, required this.subjectName, this.ncert = false, this.contentId});
  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}
class _PdfReaderScreenState extends State<PdfReaderScreen> {
  double fontSize = 16;
  int page = 1;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = widget.contentId ?? widget.title;
      final saved = context.read<AppProvider>().lastReadPage[key] ?? 1;
      if (mounted) setState(() => page = saved.clamp(1, 5));
    });
  }
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final key = widget.contentId ?? widget.title;
    final reading = app.isReadingMode;
    return Scaffold(appBar: AppBar(title: Text(widget.ncert ? 'NCERT Reader' : 'PDF Reader'), actions: [
      IconButton(onPressed: app.toggleReadingMode, icon: Icon(reading ? Icons.chrome_reader_mode : Icons.chrome_reader_mode_outlined)),
      IconButton(onPressed: app.toggleDark, icon: Icon(app.isDark ? Icons.light_mode : Icons.dark_mode)),
      IconButton(onPressed: () => app.toggleBookmark(key), icon: Icon(app.isBookmarked(key) ? Icons.star : Icons.star_border, color: gold)),
      IconButton(onPressed: () { app.markDownloaded(key); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved for offline demo access.'))); }, icon: Icon(app.isDownloaded(key) ? Icons.check_circle : Icons.download)),
    ]),
      body: Column(children: [
        Container(color: Theme.of(context).colorScheme.surfaceContainerHighest, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Row(children: [
          IconButton(onPressed: () => setState(() => fontSize = (fontSize - 1).clamp(12, 28)), icon: const Icon(Icons.text_decrease)),
          Text('${fontSize.round()} px'), IconButton(onPressed: () => setState(() => fontSize = (fontSize + 1).clamp(12, 28)), icon: const Icon(Icons.text_increase)),
          const Spacer(), Text('Page $page / 5'),
          IconButton(onPressed: () { final next = page % 5 + 1; setState(() => page = next); app.setLastReadPage(key, next); app.setProgress(widget.subjectName, next * 20); if (next == 5) app.markCompleted(key); }, icon: const Icon(Icons.navigate_next)),
        ])),
        Expanded(child: Container(color: reading ? const Color(0xFFFFF8E7) : null, child: ListView(padding: const EdgeInsets.all(22), children: [
          Text(widget.subjectName.toUpperCase(), style: TextStyle(color: reading ? const Color(0xFF72572D) : Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.bold, letterSpacing: 1.3)),
          const SizedBox(height: 12),
          Text(widget.title, style: TextStyle(fontSize: fontSize + 8, fontWeight: FontWeight.w800, color: reading ? const Color(0xFF28231C) : null)),
          const SizedBox(height: 18),
          _section('Learning objectives', 'After studying this chapter, learners will be able to explain the key ideas, connect concepts with daily life, and solve practice questions with confidence.', fontSize, reading),
          _section('1. Introduction', '${widget.chapter.name} introduces the important ideas of ${widget.subjectName}. Start by understanding the basic terms and the purpose of the topic. Build a clear foundation before moving to advanced applications.', fontSize, reading),
          _section('2. Key points to remember', '• Understand each definition in your own words.\\n• Identify the main features and examples.\\n• Connect the concept with real-life situations.\\n• Revise diagrams, formulas, and important terms.\\n• Practise questions regularly.', fontSize, reading),
          _section('3. Quick revision', 'Read the chapter summary, mark difficult terms, and attempt short-answer questions. Review your mistakes and revisit the relevant concept before the next practice session.', fontSize, reading),
          _section('Practice questions', '1. Define the central concept of this chapter.\\n2. Explain any three important features.\\n3. Give two examples from everyday life.', fontSize, reading),
          if (widget.ncert) SelectableText('Official NCERT source: ${widget.chapter.ncertUrl}', style: TextStyle(color: reading ? Colors.blue.shade800 : Colors.lightBlueAccent, fontSize: 12)),
        ]))),
      ]),
    );
  }
  Widget _section(String title, String body, double size, bool reading) => Padding(padding: const EdgeInsets.only(bottom: 22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: TextStyle(fontSize: size + 2, fontWeight: FontWeight.bold, color: reading ? const Color(0xFF5B4529) : Theme.of(context).colorScheme.secondary)),
    const SizedBox(height: 8), Text(body, style: TextStyle(fontSize: size, height: 1.65, color: reading ? const Color(0xFF28231C) : null)),
  ]));
}
