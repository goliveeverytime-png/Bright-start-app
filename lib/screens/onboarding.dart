import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  String? error;
  @override
  void dispose() { phoneController.dispose(); otpController.dispose(); super.dispose(); }

  void next() {
    final app = context.read<AppProvider>();
    setState(() => error = null);
    if (step == 0) { setState(() => step++); return; }
    if (step == 1) {
      if (phoneController.text.trim().length < 10) { setState(() => error = 'Enter a valid 10-digit mobile number'); return; }
      app.setPhone(phoneController.text.trim());
      setState(() => step++);
      return;
    }
    if (step == 2) {
      if (otpController.text.trim() != '123456') { setState(() => error = 'Incorrect OTP. Demo OTP is 123456.'); return; }
      setState(() => step++);
      return;
    }
    if (step == 3 && app.selectedClasses.isEmpty) { setState(() => error = 'Select at least one class'); return; }
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(title: Text('SETUP  •  ${step + 1}/4')),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [navy, purple], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: SafeArea(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 8),
          Text(step == 0 ? app.t('select_role') : step == 1 ? app.t('mobile_login') : step == 2 ? app.t('enter_otp') : '${app.t('choose_board')} & ${app.t('choose_class')}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (step == 0) ...[
              _choice('Student', app.role == 'Student', () => app.setRole('Student'), Icons.school),
              const SizedBox(height: 12),
              _choice('Teacher', app.role == 'Teacher', () => app.setRole('Teacher'), Icons.cast_for_education),
            ],
            if (step == 1) TextField(controller: phoneController, keyboardType: TextInputType.phone, maxLength: 10, style: const TextStyle(color: Colors.white), decoration: _input('10-digit mobile number')),
            if (step == 2) TextField(controller: otpController, keyboardType: TextInputType.number, maxLength: 6, style: const TextStyle(color: Colors.white), decoration: _input('Demo OTP: 123456')),
            if (step == 3) ...[
              const Text('Board', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(value: app.board, dropdownColor: navy, style: const TextStyle(color: Colors.white), decoration: _input('Select board'), items: ['CBSE', 'UP Board'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) { if (v != null) app.setBoard(v); }),
              const SizedBox(height: 20),
              if (app.board == 'CBSE') ...[
                const Text('Class 11-12 stream', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(value: app.stream, dropdownColor: navy, style: const TextStyle(color: Colors.white), decoration: _input('Select stream'), items: ['Science', 'Commerce', 'Arts'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) { if (v != null) app.setStream(v); }),
                const SizedBox(height: 16),
              ],
              Text(app.role == 'Student' ? 'Select one class' : 'Select multiple classes', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: List.generate(7, (i) {
                final grade = i + 6;
                final selected = app.selectedClasses.contains(grade);
                return FilterChip(label: Text('Class $grade'), selected: selected, onSelected: (_) => app.toggleClass(grade), selectedColor: gold, checkmarkColor: navy, backgroundColor: Colors.white12, labelStyle: TextStyle(color: selected ? navy : Colors.white));
              })),
            ],
            if (error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(error!, style: const TextStyle(color: Color(0xFFFFB4AB)))),
          ]))),
          SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.symmetric(vertical: 16)), onPressed: next, child: Text(step == 3 ? 'Finish & Open Home' : app.t('continue'), style: const TextStyle(fontWeight: FontWeight.bold)))),
        ]))),
      ),
    );
  }

  Widget _choice(String title, bool selected, VoidCallback onTap, IconData icon) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? gold.withOpacity(.18) : Colors.white.withOpacity(.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? gold : Colors.white24),
        ),
        child: Row(
          children: [
            Icon(icon, color: gold, size: 28),
            const SizedBox(width: 16),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            if (selected) const Icon(Icons.check_circle, color: gold),
          ],
        ),
      ),
    );
  }
  InputDecoration _input(String hint) => InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.white60), filled: true, fillColor: Colors.white.withOpacity(.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none));
}
