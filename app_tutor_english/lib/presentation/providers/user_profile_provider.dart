import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/audio_player_service.dart';
import '../../core/utils/user_profile_storage.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/tutor_policy.dart';

class UserProfileNotifier extends StateNotifier<UserProfile> {
  late final Future<void> ready;
  UserProfileNotifier() : super(const UserProfile()) {
    ready = _loadFromStorage();
  }

  /// Load persisted profile on startup
  Future<void> _loadFromStorage() async {
    final saved = await UserProfileStorage.load();
    if (mounted) {
      state = saved;
    }
  }

  Future<void> _persist() => UserProfileStorage.save(state);

  Future<void> saveIntroduction(Map<String, String> answers) async {
    final safe = TutorPolicy.memory(answers);
    if (answers.isNotEmpty && (safe.length != 4 || answers.length != 4)) {
      throw const FormatException(TutorPolicy.reminder);
    }
    final previous = state.learnerMemory;
    final next = Map<String, String>.unmodifiable(safe);
    state = state.copyWith(learnerMemory: next);
    try {
      await _persist();
    } catch (_) {
      if (mounted && identical(state.learnerMemory, next)) {
        state = state.copyWith(learnerMemory: previous);
      }
      rethrow;
    }
  }

  void setConversationTopic(String topic) {
    state = state.copyWith(conversationTopic: topic.trim());
    _persist();
  }

  void setNativeLanguage(String lang) {
    state = state.copyWith(nativeLanguage: lang);
    _persist();
  }

  void toggleInterest(String interest) {
    final current = List<String>.from(state.interests);
    if (current.contains(interest)) {
      current.remove(interest);
    } else {
      current.add(interest);
    }
    state = state.copyWith(interests: current);
    _persist();
  }

  void setSpeechSpeed(double speed) {
    state = state.copyWith(speechSpeed: speed.clamp(0.75, 1.15));
    _persist();
  }

  void setVoice(String voice) {
    state = state.copyWith(selectedVoice: voice);
    AudioPlayerService().setVoice(voice);
    _persist();
  }

  void setUsername(String name) {
    state = state.copyWith(username: name.trim());
    _persist();
  }

  void setStartingLevel(String level) {
    state = state.copyWith(startingLevel: level);
    _persist();
  }

  void completeOnboarding() {
    state = state.copyWith(isOnboarded: true);
    _persist();
  }

  Future<void> completeWelcome() async {
    state = state.copyWith(hasCompletedWelcome: true);
    await _persist();
  }

  void completeTour() {
    state = state.copyWith(hasDoneAppTour: true);
    _persist();
  }

  void resetOnboarding() {
    state = state.copyWith(isOnboarded: false, hasDoneAppTour: false);
    _persist();
  }

  Future<void> clearAllData() async {
    await UserProfileStorage.clear();
    state = const UserProfile();
  }
}

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  return UserProfileNotifier();
});

final userProfileReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(userProfileProvider.notifier).ready,
);
