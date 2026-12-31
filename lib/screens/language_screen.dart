import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';
import 'onboarding.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final languages = ['English', 'Hindi', 'Bangla'];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [navy, purple], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 34),
            const Text('BRIGHT STAR', style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 20),
            Text(app.t('select_language'), style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ...languages.map((language) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => app.setLanguage(language),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: app.language == language ? gold.withOpacity(.18) : Colors.white.withOpacity(.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: app.language == language ? gold : Colors.white24)),
                  child: Row(children: [
                    Icon(app.language == language ? Icons.radio_button_checked : Icons.language, color: gold),
                    const SizedBox(width: 14),
                    Text(language, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    if (app.language == language) const Icon(Icons.check_circle, color: gold),
                  ]),
                ),
              ),
            )),
            const Spacer(),
            SizedBox(width: double.infinity, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen())),
              child: Text(app.t('continue'), style: const TextStyle(fontWeight: FontWeight.bold)),
            )),
          ]),
        )),
      ),
    );
  }
}
