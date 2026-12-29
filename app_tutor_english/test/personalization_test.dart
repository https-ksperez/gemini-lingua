import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_tutor_english/core/utils/user_profile_storage.dart';
import 'package:app_tutor_english/data/repositories/local_curriculum_repository.dart';
import 'package:app_tutor_english/data/services/session_rag_feedback_service.dart';
import 'package:app_tutor_english/domain/models/user_profile.dart';
import 'package:app_tutor_english/domain/models/tutor_session_state.dart';
import 'package:app_tutor_english/domain/models/curriculum_node.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  const node = CurriculumNode(
      id: 'test',
      title: 'Test',
      cefrLevel: 'A1',
      prerequisites: [],
      grammarRules: [],
      targetVocabulary: [],
      practicePrompts: []);

  test('four answers survive restart, edits and deletion', () async {
    const answers = {
      'dailyLife': 'Estudio',
      'hobbies': 'Cine',
      'goal': 'Viajar',
      'preferences': 'Despacio'
    };
    await UserProfileStorage.save(const UserProfile(
        nativeLanguage: 'Français',
        learnerMemory: answers,
        conversationTopic: 'Viajes'));
    final loaded = await UserProfileStorage.load();
    expect(loaded.hasIntroduction, true);
    expect(loaded.learnerMemory, answers);
    expect(loaded.nativeLanguage, 'Français');
    expect(loaded.conversationTopic, 'Viajes');
    await UserProfileStorage.save(loaded.copyWith(learnerMemory: {}));
    expect((await UserProfileStorage.load()).learnerMemory, isEmpty);
  });

  test('old profiles and malformed memory still load', () async {
    SharedPreferences.setMockInitialValues(
        {'tutor_username': 'Ana', 'tutor_learner_memory': '{broken'});
    final loaded = await UserProfileStorage.load();
    expect(loaded.username, 'Ana');
    expect(loaded.hasIntroduction, false);
  });

  test('switching to free mode clears old lesson and old errors', () {
    const old = TutorSessionState(
        activeNode: node, errorMessage: 'old', lastTranscript: 'old');
    final free = old.copyWith(
        clearActiveNode: true, clearError: true, clearTranscript: true);
    expect(free.activeNode, isNull);
    expect(free.errorMessage, isNull);
    expect(free.lastTranscript, isNull);
  });

  test('mastery survives repository recreation and lower review scores',
      () async {
    final first = LocalCurriculumRepository();
    final nodes = await first.getCurriculumNodes();
    final id = nodes.first.id;
    await first.recordSessionScore(id, 85);
    final second = LocalCurriculumRepository();
    expect((await second.getNodeById(id))!.masteryScore, 85);
    await second.recordSessionScore(id, 50);
    final third = LocalCurriculumRepository();
    final restored = await third.getNodeById(id);
    expect(restored!.isCompleted, true);
    expect(restored.masteryScore, 85);
  });

  test('offline evaluation never fabricates a pass', () async {
    final report = await SessionRagFeedbackService().generateFeedback(
        node: node, transcriptTurns: [], recasts: []);
    expect(report.isEvaluated, false);
    expect(report.isPassed, false);
  });
}
