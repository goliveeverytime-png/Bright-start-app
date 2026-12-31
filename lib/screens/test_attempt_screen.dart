import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import 'test_result_screen.dart';

class TestAttemptScreen extends StatefulWidget {
  final Map<String, dynamic> test;
  const TestAttemptScreen({super.key, required this.test});
  @override
  State<TestAttemptScreen> createState() => _TestAttemptScreenState();
}
class _TestAttemptScreenState extends State<TestAttemptScreen> {
  int index = 0;
  int secondsLeft = 0;
  Timer? timer;
  final Map<int, int> answers = {};
  List<Map<String, dynamic>> get questions => (widget.test['questions'] as List? ?? _sampleQuestions).map((e) => Map<String, dynamic>.from(e)).toList();
  static const _sampleQuestions = [
    {'q': 'Which planet is known as the Red Planet?', 'options': ['Earth', 'Mars', 'Venus', 'Jupiter'], 'correct': 1, 'explanation': 'Mars appears reddish because of iron oxide on its surface.'},
    {'q': 'What is 12 × 8?', 'options': ['86', '92', '96', '108'], 'correct': 2, 'explanation': '12 multiplied by 8 equals 96.'},
    {'q': 'Which gas do plants absorb?', 'options': ['Oxygen', 'Nitrogen', 'Carbon dioxide', 'Hydrogen'], 'correct': 2, 'explanation': 'Plants use carbon dioxide during photosynthesis.'},
  ];
  @override
  void initState() {
    super.initState();
    secondsLeft = ((widget.test['minutes'] as num?)?.toInt() ?? 10) * 60;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft <= 1) { t.cancel(); _submit(); } else if (mounted) setState(() => secondsLeft--);
    });
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  void _submit() {
    timer?.cancel();
    final q = questions;
    var correct = 0;
    for (var i = 0; i < q.length; i++) { if (answers[i] == (q[i]['correct'] as num).toInt()) correct++; }
    final wrong = answers.length - correct;
    final score = correct * ((widget.test['marks'] as num?)?.toDouble() ?? 1) - wrong * .25;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TestResultScreen(test: widget.test, questions: q, answers: answers, correct: correct, wrong: wrong, score: score)));
  }
  @override
  Widget build(BuildContext context) {
    final q = questions[index];
    final options = (q['options'] as List).cast<String>();
    return Scaffold(appBar: AppBar(title: Text(widget.test['title'] ?? 'Test'), actions: [Padding(padding: const EdgeInsets.all(16), child: Text('${secondsLeft ~/ 60}:${(secondsLeft % 60).toString().padLeft(2, '0')}', style: const TextStyle(fontWeight: FontWeight.bold)))]),
      body: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LinearProgressIndicator(value: (index + 1) / questions.length, minHeight: 6),
        const SizedBox(height: 18),
        Text('Question ${index + 1} of ${questions.length}', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Text(q['q'] as String, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        ...List.generate(4, (i) => Card(child: RadioListTile<int>(value: i, groupValue: answers[index], title: Text(options[i]), onChanged: (v) => setState(() => answers[index] = v!)))),
        const Spacer(),
        const Text('Negative marking: 0.25 marks deducted for each incorrect answer.', style: TextStyle(color: Colors.orange, fontSize: 12)),
        const SizedBox(height: 12),
        Row(children: [
          OutlinedButton(onPressed: index == 0 ? null : () => setState(() => index--), child: const Text('Previous')),
          const Spacer(),
          if (index < questions.length - 1) FilledButton(onPressed: () => setState(() => index++), child: const Text('Next')) else FilledButton(style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy), onPressed: _submit, child: const Text('Submit Test')),
        ]),
      ])),
    );
  }
}
