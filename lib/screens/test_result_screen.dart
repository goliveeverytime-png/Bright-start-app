import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';

class TestResultScreen extends StatefulWidget {
  final Map<String, dynamic> test;
  final List<Map<String, dynamic>> questions;
  final Map<int, int> answers;
  final int correct, wrong;
  final double score;
  const TestResultScreen({super.key, required this.test, required this.questions, required this.answers, required this.correct, required this.wrong, required this.score});
  @override
  State<TestResultScreen> createState() => _TestResultScreenState();
}
class _TestResultScreenState extends State<TestResultScreen> {
  bool saved = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!saved) {
      saved = true;
      context.read<AppProvider>().saveTestResult({'title': widget.test['title'] ?? 'Practice Test', 'score': widget.score, 'correct': widget.correct, 'wrong': widget.wrong, 'date': DateTime.now().toIso8601String()});
    }
  }
  @override
  Widget build(BuildContext context) {
    final total = widget.questions.length;
    final percent = total == 0 ? 0.0 : widget.correct * 100 / total;
    return Scaffold(appBar: AppBar(title: const Text('Test Result')), body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [navy, purple])), child: Column(children: [
        const Icon(Icons.emoji_events, color: gold, size: 42),
        Text('${widget.score.toStringAsFixed(2)} / ${widget.test['totalMarks'] ?? total}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
        Text('${percent.toStringAsFixed(1)}%  •  ${percent >= 40 ? 'PASS' : 'KEEP PRACTISING'}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text('${widget.correct} correct  •  ${widget.wrong} incorrect  •  ${total - widget.answers.length} skipped', style: const TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 16),
      const Text('Top 3 • Demo leaderboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      const ListTile(leading: Text('🥇'), title: Text('Aarav'), trailing: Text('98%')),
      const ListTile(leading: Text('🥈'), title: Text('Meera'), trailing: Text('94%')),
      ListTile(leading: const Text('🥉'), title: const Text('You'), trailing: Text('${percent.toStringAsFixed(0)}%')),
      const Divider(),
      const Text('Answer review', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      ...List.generate(total, (i) {
        final q = widget.questions[i];
        final correctIndex = (q['correct'] as num).toInt();
        final selected = widget.answers[i];
        final opts = (q['options'] as List).cast<String>();
        return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Q${i + 1}. ${q['q']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Your answer: ${selected == null ? 'Skipped' : opts[selected]}', style: TextStyle(color: selected == correctIndex ? Colors.green : Colors.red)),
          Text('Correct: ${opts[correctIndex]}', style: const TextStyle(color: Colors.green)),
          Text('Explanation: ${q['explanation'] ?? 'Review this concept in the chapter notes.'}'),
        ])));
      }),
      FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mistakes summary saved as a demo report. PDF export can be added with a PDF package.'))), icon: const Icon(Icons.picture_as_pdf), label: const Text('Mistakes PDF Download')),
      OutlinedButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Back to Home')),
    ]));
  }
}
