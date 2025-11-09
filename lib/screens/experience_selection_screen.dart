import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/experience.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/experience_card.dart';
import 'onboarding_question_screen.dart';
import '../utils/constants.dart';

class ExperienceSelectionScreen extends ConsumerStatefulWidget {
  const ExperienceSelectionScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExperienceSelectionScreen> createState() =>
      _ExperienceSelectionScreenState();
}

class _ExperienceSelectionScreenState
    extends ConsumerState<ExperienceSelectionScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(experiencesProvider.notifier).loadExperiences();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasInputOrSelection {
    final selected = ref.read(experiencesProvider.notifier).selectedIds;
    return selected.isNotEmpty || _controller.text.trim().isNotEmpty;
  }

  void _onNext() {
    final selectedIds =
    ref.read(experiencesProvider).where((e) => e.isSelected).map((e) => e.id).toList();
    ref.read(onboardingProvider.notifier).setSelectedExperienceIds(selectedIds);
    ref.read(onboardingProvider.notifier).setExperienceText(_controller.text.trim());
    ref.read(onboardingProvider.notifier).logState();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OnboardingQuestionScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final experiences = ref.watch(experiencesProvider);
    final themeText = GoogleFonts.inter(color: Colors.white);

    return Scaffold(
      backgroundColor: const Color(Constants.bg),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Container(
          height: 6,
          width: double.infinity,
          margin: const EdgeInsets.only(right: 32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white12,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.35,
            child: Container(
              margin: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What kind of hotspots do you want to host?',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 14),
            SizedBox(
              height: 130,
              child: experiences.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final e = experiences[index];
                  return SizedBox(
                    width: 120,
                    child: ExperienceCard(
                      experience: e,
                      onTap: () {
                        ref.read(experiencesProvider.notifier).toggleSelection(e.id);
                      },
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemCount: experiences.length,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _controller,
              maxLines: 3,
              maxLength: 250,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(Constants.panel),
                border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(10)),
                hintText: '/ Describe your perfect hotspot',
                hintStyle: const TextStyle(color: Colors.white54),
                contentPadding: const EdgeInsets.all(14),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _hasInputOrSelection ? Colors.white : Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextButton(
                        onPressed: _hasInputOrSelection ? _onNext : null,
                        child: Text(
                          'Next',
                          style: TextStyle(
                            color: _hasInputOrSelection ? Colors.black : Colors.white38,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
