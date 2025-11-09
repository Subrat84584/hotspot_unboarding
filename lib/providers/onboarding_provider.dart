import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/experience.dart';
import '../services/api_service.dart';

/// -----------------------------
/// API Service Provider
/// -----------------------------
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// -----------------------------
/// Experiences Provider
/// -----------------------------
final experiencesProvider =
StateNotifierProvider<ExperiencesNotifier, List<Experience>>((ref) {
  return ExperiencesNotifier(ref);
});

class ExperiencesNotifier extends StateNotifier<List<Experience>> {
  final Ref ref; // ✅ new syntax
  ExperiencesNotifier(this.ref) : super([]);

  /// Fetch all experiences from API
  Future<void> loadExperiences() async {
    try {
      final api = ref.read(apiServiceProvider);
      final list = await api.fetchExperiences();
      state = list;
      print('✅ Experiences loaded: ${state.length}');
    } catch (e) {
      print('❌ Error loading experiences: $e');
    }
  }

  /// Toggle selection (immutable)
  void toggleSelection(int id) {
    state = [
      for (final e in state)
        if (e.id == id)
          e.copyWith(isSelected: !e.isSelected)
        else
          e
    ];
  }

  /// Return all selected IDs
  List<int> get selectedIds =>
      state.where((e) => e.isSelected).map((e) => e.id).toList();
}

/// -----------------------------
/// Onboarding Form State
/// -----------------------------
class OnboardingState {
  final List<int> selectedExperienceIds;
  final String experienceText;
  final String questionText;
  final String? audioPath;
  final String? videoPath;

  OnboardingState({
    this.selectedExperienceIds = const [],
    this.experienceText = '',
    this.questionText = '',
    this.audioPath,
    this.videoPath,
  });

  OnboardingState copyWith({
    List<int>? selectedExperienceIds,
    String? experienceText,
    String? questionText,
    String? audioPath,
    String? videoPath,
  }) {
    return OnboardingState(
      selectedExperienceIds:
      selectedExperienceIds ?? this.selectedExperienceIds,
      experienceText: experienceText ?? this.experienceText,
      questionText: questionText ?? this.questionText,
      audioPath: audioPath ?? this.audioPath,
      videoPath: videoPath ?? this.videoPath,
    );
  }
}

/// -----------------------------
/// Onboarding Provider
/// -----------------------------
final onboardingProvider =
StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier();
});

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(OnboardingState());

  void setSelectedExperienceIds(List<int> ids) {
    state = state.copyWith(selectedExperienceIds: ids);
  }

  void setExperienceText(String text) {
    state = state.copyWith(experienceText: text);
  }

  void setQuestionText(String text) {
    state = state.copyWith(questionText: text);
  }

  void setAudioPath(String? p) {
    state = state.copyWith(audioPath: p);
  }

  void setVideoPath(String? p) {
    state = state.copyWith(videoPath: p);
  }

  /// Debug log of full state
  void logState() {
    print('--- Onboarding State ---');
    print('SelectedExperienceIds: ${state.selectedExperienceIds}');
    print('ExperienceText: ${state.experienceText}');
    print('QuestionText: ${state.questionText}');
    print('Audio: ${state.audioPath}');
    print('Video: ${state.videoPath}');
  }
}

/// -----------------------------
/// Helper: Add copyWith for Experience model
/// -----------------------------
extension ExperienceCopy on Experience {
  Experience copyWith({bool? isSelected}) {
    return Experience(
      id: id,
      name: name,
      tagline: tagline,
      description: description,
      imageUrl: imageUrl,
      iconUrl: iconUrl,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
