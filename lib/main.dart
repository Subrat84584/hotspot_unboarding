import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/experience_selection_screen.dart';

void main() {
  runApp(const ProviderScope(child: HotspotOnboardingApp()));
}

class HotspotOnboardingApp extends StatelessWidget {
  const HotspotOnboardingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotspot Onboarding',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0E0E10),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.indigo).copyWith(secondary: Colors.green),
        useMaterial3: false,
      ),
      home: const ExperienceSelectionScreen(),
    );
  }
}
