import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/gemini_live_audio_service.dart';
import '../../data/services/session_rag_feedback_service.dart';
import '../../domain/models/curriculum_node.dart';
import '../../domain/models/recast_feedback.dart';
import '../../domain/models/session_feedback_report.dart';
import '../../domain/models/tutor_session_state.dart';
import 'curriculum_provider.dart';
import '../../domain/models/vocabulary_category.dart';
import 'user_profile_provider.dart';

class LiveTutorNotifier extends StateNotifier<TutorSessionState> {
  final Ref _ref;
  GeminiLiveAudioService? _audioService;
  final SessionRagFeedbackService _ragFeedbackService;
  int _sessionGeneration = 0;
  List<CurriculumNode> _sessionPrerequisites = const [];

  LiveTutorNotifier(this._ref, {SessionRagFeedbackService? feedbackService})
    : _ragFeedbackService = feedbackService ?? SessionRagFeedbackService(),
      super(const TutorSessionState()) {
    _initService();
  }

  void _initService() {
    _audioService = GeminiLiveAudioService(
      onStateChanged: (voiceState) {
        if (mounted && state.voiceState != voiceState) {
          state = state.copyWith(voiceState: voiceState);
        }
      },
      onAmplitudeChanged: (amplitude) {
        if (mounted) state = state.copyWith(audioAmplitude: amplitude);
      },
      onRecastReceived: (recast) {
        if (!mounted) return;
        final updatedHistory = [recast, ...state.recastHistory];
        state = state.copyWith(activeRecast: recast, recastHistory: updatedHistory);
      },
      onTranscriptReceived: (transcript) {
        if (!mounted) return;
        // The audio service emits complete, filtered turns. Keep only the
        // learner's answers for an actual lesson, never free conversations.
        if (state.activeNode == null || !transcript.startsWith('🎤 ')) return;
        final updatedTurns = [...state.sessionTurns, transcript];
        if (updatedTurns.length > 200) updatedTurns.removeAt(0);
        state = state.copyWith(lastTranscript: updatedTurns.last, sessionTurns: updatedTurns);
      },
      onError: (errorMsg) {
        if (!mounted) return;
        state = state.copyWith(
          voiceState: VoiceState.error,
          sessionTurns: const [],
          clearTranscript: true,
          errorMessage: errorMsg,
        );
      },
      onLessonCompleted: () {
        // The service verifies mode and practice evidence before raising this.
        if (mounted) {
          state = state.copyWith(lessonAutoCompleted: true);
          endSession();
        }
      },
    );
  }

  void setSpeechSpeed(double speed) {
    _ref.read(userProfileProvider.notifier).setSpeechSpeed(speed);
    _audioService?.setSpeechSpeed(speed);
  }

  void setVoice(String voice) {
    _audioService?.setVoice(voice);
  }

  void sendTextMessage(String text) {
    _audioService?.sendTextMessage(text);
  }

  void requestClarification() => _audioService?.requestClarification();

  /// Start a structured curriculum lesson session
  Future<void> startSession(CurriculumNode node, {bool forceSimulation = false}) async {
    if (node.isLocked ||
        state.isConnected ||
        state.voiceState == VoiceState.connecting ||
        state.voiceState == VoiceState.evaluating) {
      return;
    }
    final profile = _ref.read(userProfileProvider);
    _audioService?.setVoice(profile.selectedVoice);
    _audioService?.setSpeechSpeed(profile.speechSpeed);
    _audioService?.setUserInfo(
      username: profile.username,
      interests: profile.interests.join(', '),
      nativeLanguage: profile.nativeLanguage,
      memory: profile.learnerMemory,
      topic: profile.conversationTopic,
    );

    state = state.copyWith(
      voiceState: VoiceState.connecting,
      activeNode: node,
      sessionTurns: [],
      clearActiveRecast: true,
      clearError: true,
      clearTranscript: true,
      isMuted: false,
      recastHistory: [],
      lessonAutoCompleted: false,
    );
    final generation = ++_sessionGeneration;
    try {
      final repository = _ref.read(curriculumRepositoryProvider);
      final retrieved = await Future.wait(node.prerequisites.map(repository.getNodeById));
      if (!mounted || generation != _sessionGeneration) return;
      _sessionPrerequisites = retrieved.whereType<CurriculumNode>().toList();
    } catch (_) {
      if (mounted && generation == _sessionGeneration) {
        state = state.copyWith(
          voiceState: VoiceState.error,
          errorMessage: "No se pudo preparar el contenido del nivel. Inténtalo otra vez.",
        );
      }
      return;
    }
    await _audioService?.connect(
      activeNode: node,
      prerequisiteNodes: _sessionPrerequisites,
      forceSimulation: forceSimulation,
    );
  }

  /// Start a free-speaking conversation session (no curriculum node)
  Future<void> startFreeSession({VocabularyCategory? vocabulary}) async {
    if (state.isConnected ||
        state.voiceState == VoiceState.connecting ||
        state.voiceState == VoiceState.evaluating) {
      return;
    }
    final profile = _ref.read(userProfileProvider);
    _audioService?.setVoice(profile.selectedVoice);
    _audioService?.setSpeechSpeed(profile.speechSpeed);
    _audioService?.setUserInfo(
      username: profile.username,
      interests: profile.interests.join(', '),
      nativeLanguage: profile.nativeLanguage,
      memory: profile.learnerMemory,
      topic: profile.conversationTopic,
    );

    state = state.copyWith(
      clearActiveNode: true,
      sessionTurns: [],
      clearActiveRecast: true,
      clearError: true,
      clearTranscript: true,
      isMuted: false,
      recastHistory: [],
      lessonAutoCompleted: false,
    );
    if (vocabulary != null) {
      await _audioService?.connectVocabulary(category: vocabulary);
      return;
    }
    await _audioService?.connectFree(cefrLevel: profile.startingLevel);
  }

  /// Ends the live voice session and triggers Graph-Linked RAG evaluation
  Future<SessionFeedbackReport?> endSession() async {
    if (state.voiceState == VoiceState.evaluating ||
        state.voiceState == VoiceState.disconnected) {
      return null;
    }
    final currentNode = state.activeNode;
    final currentPrerequisites = List<CurriculumNode>.from(_sessionPrerequisites);
    final generation = ++_sessionGeneration;
    final currentTurns = List<String>.from(state.sessionTurns);
    final currentRecasts = List<RecastFeedback>.from(state.recastHistory.take(5));

    _audioService?.disconnect();

    // Free mode — no RAG evaluation, just disconnect
    if (currentNode == null) {
      if (mounted) {
        state = state.copyWith(
          voiceState: VoiceState.disconnected,
          sessionTurns: const [],
          recastHistory: const [],
          clearActiveRecast: true,
          clearTranscript: true,
          audioAmplitude: 0.0,
        );
      }
      return null;
    }

    if (!mounted) return null;

    // Indicate that RAG evaluation is occurring
    state = state.copyWith(voiceState: VoiceState.evaluating, audioAmplitude: 0.0);

    final profile = _ref.read(userProfileProvider);
    final report = await _ragFeedbackService.generateFeedback(
      node: currentNode,
      prerequisiteNodes: currentPrerequisites,
      transcriptTurns: currentTurns,
      recasts: currentRecasts,
      nativeLanguage: profile.nativeLanguage,
    );

    if (!mounted || generation != _sessionGeneration) return report;
    // Save score in local curriculum repository
    final repo = _ref.read(curriculumRepositoryProvider);
    String? saveError;
    if (report.isEvaluated) {
      try {
        await repo
            .recordSessionScore(currentNode.id, report.overallScore)
            .timeout(const Duration(seconds: 8));
      } catch (_) {
        saveError =
            "No se pudo guardar el progreso de esta lección. Puedes volver a intentarlo.";
      }
    }
    if (!mounted || generation != _sessionGeneration) return report;

    // Invalidate providers so graph and progress bars update instantly
    _ref.invalidate(curriculumNodesProvider);
    _ref.invalidate(cefrProgressProvider);

    if (!mounted) return null;

    final updatedReports = [report, ...state.reportsHistory];
    state = state.copyWith(
      voiceState: VoiceState.disconnected,
      sessionTurns: const [],
      clearTranscript: true,
      lastReport: report,
      errorMessage: saveError,
      reportsHistory: updatedReports,
      clearActiveRecast: true,
    );

    return report;
  }

  void cancelSession() {
    _sessionGeneration++;
    _sessionPrerequisites = const [];
    _audioService?.disconnect();
    state = state.copyWith(
      voiceState: VoiceState.disconnected,
      clearActiveNode: true,
      sessionTurns: const [],
      recastHistory: const [],
      clearError: true,
      clearTranscript: true,
      clearActiveRecast: true,
      audioAmplitude: 0,
    );
  }

  void continueResponse() => _audioService?.continueResponse();

  void finishUserTurn() => _audioService?.finishUserTurn();

  void toggleMute() {
    final muted = !state.isMuted;
    _audioService?.setMuted(muted);
    state = state.copyWith(isMuted: muted);
  }

  void dismissActiveRecast() {
    state = state.copyWith(clearActiveRecast: true);
  }

  @override
  void dispose() {
    _sessionGeneration++;
    _audioService?.dispose();
    super.dispose();
  }
}

final liveTutorProvider = StateNotifierProvider<LiveTutorNotifier, TutorSessionState>((ref) {
  return LiveTutorNotifier(ref);
});
