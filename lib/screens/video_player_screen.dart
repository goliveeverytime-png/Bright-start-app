import 'package:flutter/material.dart';
import '../main.dart';
class VideoPlayerScreen extends StatefulWidget {
  final String title;
  final String teacher;
  final String duration;
  const VideoPlayerScreen({super.key, required this.title, required this.teacher, required this.duration});
  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}
class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool playing = false;
  bool fullScreen = false;
  double progress = .28;
  double speed = 1;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: fullScreen ? null : AppBar(title: const Text('Video Lecture')),
    body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 3, child: Container(width: double.infinity, decoration: const BoxDecoration(gradient: LinearGradient(colors: [navy, purple], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Stack(alignment: Alignment.center, children: [
        const Positioned(top: 22, child: Icon(Icons.auto_awesome, color: Colors.white24, size: 70)),
        IconButton(iconSize: 76, onPressed: () => setState(() => playing = !playing), icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: gold)),
        Positioned(bottom: 12, right: 12, child: IconButton(onPressed: () => setState(() => fullScreen = !fullScreen), icon: Icon(fullScreen ? Icons.fullscreen_exit : Icons.fullscreen, color: Colors.white))),
        Positioned(bottom: 18, left: 16, child: Text(playing ? 'PLAYING • DEMO PLAYER' : 'LECTURE PREVIEW', style: const TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1))),
      ]))),
      if (!fullScreen) Expanded(flex: 2, child: ListView(padding: const EdgeInsets.all(20), children: [
        Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('By ${widget.teacher}', style: TextStyle(color: Theme.of(context).hintColor)),
        const SizedBox(height: 18),
        Row(children: [Text(_time(progress), style: const TextStyle(fontSize: 12)), Expanded(child: Slider(value: progress, onChanged: (v) => setState(() => progress = v))), Text(widget.duration, style: const TextStyle(fontSize: 12))]),
        Row(children: [const Icon(Icons.speed), const SizedBox(width: 8), const Text('Playback speed'), const Spacer(), DropdownButton<double>(value: speed, items: <double>[0.75, 1.0, 1.25, 1.5, 2.0].map((v) => DropdownMenuItem<double>(value: v, child: Text('${v}x'))).toList(), onChanged: (v) { if (v != null) setState(() => speed = v); })]),
        const SizedBox(height: 8),
        const Text('This is an interactive player-style preview. Connect a hosted lecture video to enable actual video playback.', style: TextStyle(fontSize: 12, color: Colors.grey)),
      ])),
    ])),
  );
  String _time(double value) => '0${(value * 18).floor()}:${((value * 60).floor() % 60).toString().padLeft(2, '0')}';
}
