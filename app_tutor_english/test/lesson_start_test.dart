import 'package:flutter/material.dart';
import 'package:app_tutor_english/domain/models/session_feedback_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_tutor_english/domain/models/curriculum_node.dart';
import 'package:app_tutor_english/domain/models/tutor_session_state.dart';
import 'package:app_tutor_english/presentation/providers/live_tutor_provider.dart';
import 'package:app_tutor_english/presentation/providers/user_profile_provider.dart';
import 'package:app_tutor_english/presentation/screens/live_tutor_screen.dart';
import 'package:app_tutor_english/presentation/screens/learning_loading_screen.dart';

class FakeTutor extends LiveTutorNotifier {
  FakeTutor(super.ref);
  int starts = 0;
  @override
  Future<void> startSession(CurriculumNode node,
      {bool forceSimulation = false}) async {
    starts++;
    state = state.copyWith(activeNode: node, voiceState: VoiceState.connecting);
  }

  void finishAutomatically() {
    state = state.copyWith(
        voiceState: VoiceState.disconnected,
        lastReport: SessionFeedbackReport(
            nodeId: "test",
            nodeTitle: "Greetings",
            cefrLevel: "A1",
            overallScore: 80,
            grammarScore: 80,
            vocabularyScore: 80,
            fluencyScore: 80,
            strengths: ["Buen vocabulario"],
            areasForImprovement: ["Practica preguntas"],
            recastFeedback: [],
            recommendedBookDrills: [],
            tutorSummary: "Informe basado en la lección",
            timestamp: DateTime.now()));
  }

  void speak() {
    state = state.copyWith(
        voiceState: VoiceState.tutorSpeaking,
        lastTranscript: 'PRIVATE TRANSCRIPT');
  }
}

void main() {
  testWidgets(
      'a lesson starts once, prepares behind loading, and hides transcripts',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    late FakeTutor tutor;
    final container = ProviderContainer(overrides: [
      liveTutorProvider.overrideWith((ref) => tutor = FakeTutor(ref)),
    ]);
    addTearDown(container.dispose);
    await tester
        .runAsync(() => container.read(userProfileProvider.notifier).ready);
    const node = CurriculumNode(
        id: 'test',
        title: 'Greetings',
        cefrLevel: 'A1',
        prerequisites: [],
        grammarRules: [],
        targetVocabulary: [],
        practicePrompts: []);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
            home: LiveTutorScreen(lesson: node, autoStart: true))));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(tutor.starts, 1);
    expect(find.byType(LearningLoadingScreen), findsOneWidget);
    tutor.speak();
    await tester.pump();
    expect(find.byType(LearningLoadingScreen), findsNothing);
    expect(find.text('PRIVATE TRANSCRIPT'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    tutor.finishAutomatically();
    await tester.pumpAndSettle();
    expect(find.text("Informe basado en la lección"), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
