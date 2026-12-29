import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_tutor_english/presentation/providers/live_tutor_provider.dart';
import 'package:app_tutor_english/presentation/providers/curriculum_provider.dart';
import 'package:app_tutor_english/presentation/providers/user_profile_provider.dart';
import 'package:app_tutor_english/data/services/session_rag_feedback_service.dart';
import 'package:app_tutor_english/data/repositories/local_curriculum_repository.dart';
import 'package:app_tutor_english/domain/models/curriculum_node.dart';
import 'package:app_tutor_english/domain/models/recast_feedback.dart';
import 'package:app_tutor_english/domain/models/session_feedback_report.dart';
import 'package:app_tutor_english/domain/models/tutor_session_state.dart';

const node = CurriculumNode(
    id: 'first',
    title: 'First',
    cefrLevel: 'A1',
    prerequisites: [],
    grammarRules: [],
    targetVocabulary: [],
    practicePrompts: []);
SessionFeedbackReport report() => SessionFeedbackReport(
    nodeId: 'first',
    nodeTitle: 'First',
    cefrLevel: 'A1',
    overallScore: 80,
    grammarScore: 80,
    vocabularyScore: 80,
    fluencyScore: 80,
    strengths: [],
    areasForImprovement: [],
    recastFeedback: [],
    recommendedBookDrills: [],
    tutorSummary: 'Good work',
    timestamp: DateTime.now());

class DelayedFeedback extends SessionRagFeedbackService {
  final result = Completer<SessionFeedbackReport>();
  @override
  Future<SessionFeedbackReport> generateFeedback({
    required CurriculumNode node,
    required List<String> transcriptTurns,
    required List<RecastFeedback> recasts,
    String nativeLanguage = 'Español',
    List<CurriculumNode> prerequisiteNodes = const [],
  }) =>
      result.future;
}

class BrokenStorage extends LocalCurriculumRepository {
  @override
  Future<void> recordSessionScore(String id, int score) async =>
      throw StateError('disk unavailable');
}

class TestTutor extends LiveTutorNotifier {
  TestTutor(super.ref, {super.feedbackService});
  void seed(CurriculumNode lesson) {
    state =
        state.copyWith(activeNode: lesson, voiceState: VoiceState.listening);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final cancel in [false, true]) {
    test(
        cancel
            ? 'old evaluation cannot replace a newer conversation'
            : 'score storage failure releases the session for the next lesson',
        () async {
      SharedPreferences.setMockInitialValues({});
      final feedback = DelayedFeedback();
      late TestTutor tutor;
      final container = ProviderContainer(overrides: [
        curriculumRepositoryProvider.overrideWithValue(BrokenStorage()),
        liveTutorProvider.overrideWith(
            (ref) => tutor = TestTutor(ref, feedbackService: feedback)),
      ]);
      addTearDown(container.dispose);
      await container.read(userProfileProvider.notifier).ready;
      container.read(liveTutorProvider);
      tutor.seed(node);
      final ending = tutor.endSession();
      if (cancel) {
        tutor.cancelSession();
        tutor.seed(node.copyWith(id: 'second'));
      }
      feedback.result.complete(report());
      await ending;
      final state = container.read(liveTutorProvider);
      if (cancel) {
        expect(state.activeNode?.id, 'second');
        expect(state.voiceState, VoiceState.listening);
        expect(state.lastReport, isNull);
      } else {
        expect(state.voiceState, VoiceState.disconnected);
        expect(state.lastReport?.overallScore, 80);
        expect(state.errorMessage, contains('guardar'));
      }
    });
  }
}
