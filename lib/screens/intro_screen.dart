import 'package:flutter/material.dart';
import '../main.dart';
import 'language_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}
class _IntroScreenState extends State<IntroScreen> {
  int index = 0;
  final pages = const [
    ('LEARN', 'Understand every concept with structured lessons.', Icons.menu_book_rounded),
    ('TEST', 'Practise, measure your progress and improve.', Icons.quiz_rounded),
    ('GROW', 'Build confidence one chapter at a time.', Icons.auto_awesome),
  ];
  @override
  Widget build(BuildContext context) {
    final page = pages[index];
    return Scaffold(body: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [navy, purple], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
      const Spacer(),
      Icon(page.$3, color: gold, size: 92),
      const SizedBox(height: 28),
      Text(page.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 30, letterSpacing: 3)),
      const SizedBox(height: 12),
      Text(page.$2, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
      const Spacer(),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => Container(margin: const EdgeInsets.all(4), width: i == index ? 24 : 8, height: 8, decoration: BoxDecoration(color: i == index ? gold : Colors.white38, borderRadius: BorderRadius.circular(8))))),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy), onPressed: () { if (index < 2) setState(() => index++); else Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LanguageScreen())); }, child: Text(index == 2 ? 'Get Started' : 'Next'))),
      TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LanguageScreen())), child: const Text('Skip', style: TextStyle(color: Colors.white70))),
    ])))));
  }
}
