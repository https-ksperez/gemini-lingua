import '../models/curriculum_node.dart';

/// Retrieve the chosen lesson and its direct prerequisite nodes, never unrelated units.
class LessonKnowledge {
  final CurriculumNode node;
  final List<CurriculumNode> prerequisites;
  LessonKnowledge(this.node, {List<CurriculumNode> prerequisites = const []})
      : prerequisites = List.unmodifiable(
            prerequisites.where((n) => node.prerequisites.contains(n.id)));

  static Map<String, dynamic> _data(CurriculumNode n) => {
        'nodeId': n.id,
        'topic': n.title,
        'level': n.cefrLevel,
        'prerequisiteIds': n.prerequisites,
        'grammar': n.grammarRules,
        'theory': n.pedagogicalTheory,
        'vocabulary': n.targetVocabulary,
        'pitfalls': n.commonPitfalls,
        'practicePrompts': n.practicePrompts,
        'bookDrills': n.bookDrills,
        'rubric': n.rubricCriteria,
      };
  Map<String, dynamic> toJson() => {
        'selectedLesson': _data(node),
        'prerequisiteLessons': prerequisites.map(_data).toList(),
      };

  List<String> get openingSteps => [
        'LESSON OPENING 1/3 — OBJECTIVE. Speak first in NATIVE_LANGUAGE. Welcome the learner and name the selected lesson. Explain what they will be able to do and why it matters in daily life, using the selectedLesson and relevant prerequisiteLessons in RETRIEVED LESSON KNOWLEDGE. Do not ask a question, begin a drill, give a grade, or end the lesson. The application will request the next explanation segment.',
        'LESSON OPENING 2/3 — TEACH. Continue the same explanation without another greeting. In NATIVE_LANGUAGE explain every grammar rule in selectedLesson in plain language, including when and how to use it. Draw on the supplied theory. Give at least two complete English examples and explain their meaning and construction in NATIVE_LANGUAGE. For a vocabulary or pronunciation lesson, teach the supplied vocabulary and its usage instead. Spend enough detail to teach, not merely list topics. Do not quiz or ask a question yet. Never end the lesson here.',
        'LESSON OPENING 3/3 — CHECK UNDERSTANDING. Explain the supplied common pitfalls with one incorrect/correct example when applicable, introduce relevant target vocabulary in context, and briefly summarize the skill. Only now ask in NATIVE_LANGUAGE: would you like me to continue speaking English or stay in NATIVE_LANGUAGE? Mention they can ask for another explanation first. Wait for their explicit language choice before using practicePrompts and bookDrills. Use their chosen language for subsequent questions and guidance while keeping English examples and target words in English. Do not start the exercise or end the lesson in this turn.',
      ];
}
