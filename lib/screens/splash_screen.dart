import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import 'intro_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { super.initState(); Timer(const Duration(seconds: 2), () { if (mounted) Navigator.pushReplacement(context, PageRouteBuilder(pageBuilder: (_, a, __) => const IntroScreen(), transitionDuration: const Duration(milliseconds: 200), transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.03, 0), end: Offset.zero).animate(a), child: child)))); }); }
  @override
  Widget build(BuildContext context) => Scaffold(body: Container(width: double.infinity, decoration: const BoxDecoration(gradient: LinearGradient(colors: [navy, purple], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.auto_awesome, color: gold, size: 64), SizedBox(height: 18),
    Text('BRIGHT STAR', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2)),
    SizedBox(height: 8), Text('LEARN  •  SHINE  •  GROW', style: TextStyle(color: gold, fontSize: 13, letterSpacing: 2, fontWeight: FontWeight.bold)),
  ])));
}
