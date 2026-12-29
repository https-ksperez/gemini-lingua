import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:app_tutor_english/core/constants/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_tutor_english/domain/models/curriculum_node.dart';
import 'package:app_tutor_english/domain/models/lesson_knowledge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'each packaged English lesson is unique and reachable from the starting units',
    () async {
      final raw = jsonDecode(await rootBundle.loadString(AppConstants.curriculumAssetPath));
      final nodes = (raw['nodes'] as List)
          .map((json) => CurriculumNode.fromJson(json))
          .toList();
      expect(nodes, isNotEmpty);
      final ids = nodes.map((n) => n.id).toSet();
      expect(ids, hasLength(nodes.length));
      expect(ids, isNot(contains('')));
      final reached = <String>{};
      while (reached.length < nodes.length) {
        final before = reached.length;
        for (final node in nodes) {
          expect(node.practicePrompts, isNotEmpty, reason: node.id);
          if (node.prerequisites.every(reached.contains)) reached.add(node.id);
        }
        expect(
          reached.length,
          greaterThan(before),
          reason: ids.difference(reached).join(', '),
        );
      }
    },
  );
  test('RAG context contains only selected node and its direct prerequisites', () {
    const node = CurriculumNode(
      id: 'lesson',
      title: 'Lesson',
      cefrLevel: 'A1',
      prerequisites: ['prior'],
      grammarRules: ['selected rule'],
      targetVocabulary: [],
      practicePrompts: [],
    );
    const prior = CurriculumNode(
      id: 'prior',
      title: 'Prior',
      cefrLevel: 'A1',
      prerequisites: [],
      grammarRules: ['prior rule'],
      targetVocabulary: [],
      practicePrompts: [],
    );
    const unrelated = CurriculumNode(
      id: 'other',
      title: 'Other',
      cefrLevel: 'C1',
      prerequisites: [],
      grammarRules: ['unrelated rule'],
      targetVocabulary: [],
      practicePrompts: [],
    );
    final context = LessonKnowledge(node, prerequisites: [prior, unrelated]);
    expect(context.prerequisites.map((n) => n.id), ['prior']);
    expect(context.toJson()['selectedLesson']['grammar'], ['selected rule']);
    expect(context.toJson().toString(), isNot(contains('unrelated rule')));
    expect(context.openingSteps, hasLength(3));
  });
}
