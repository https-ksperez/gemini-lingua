/// Represents a node in the CEFR English Learning Curriculum Graph with embedded Local RAG Knowledge
class CurriculumNode {
  final String id;
  final String title;
  final String cefrLevel;
  final List<String> prerequisites;
  final List<String> grammarRules;
  final List<String> targetVocabulary;
  final List<String> practicePrompts;

  // Local RAG Pedagogical Knowledge Base
  final List<String> pedagogicalTheory;
  final List<String> commonPitfalls;
  final List<String> bookDrills;
  final List<String> rubricCriteria;

  // Progress & Mastery
  final bool isCompleted;
  final bool isLocked;
  final int masteryScore; // 0 to 100%

  const CurriculumNode({
    required this.id,
    required this.title,
    required this.cefrLevel,
    required this.prerequisites,
    required this.grammarRules,
    required this.targetVocabulary,
    required this.practicePrompts,
    this.pedagogicalTheory = const [],
    this.commonPitfalls = const [],
    this.bookDrills = const [],
    this.rubricCriteria = const [],
    this.isCompleted = false,
    this.isLocked = false,
    this.masteryScore = 0,
  });

  factory CurriculumNode.fromJson(
    Map<String, dynamic> json, {
    bool isCompleted = false,
    bool isLocked = false,
    int masteryScore = 0,
  }) {
    return CurriculumNode(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      cefrLevel: json['cefr_level'] as String? ?? 'A1',
      prerequisites: (json['prerequisites'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      grammarRules: (json['grammar_rules'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      targetVocabulary: (json['target_vocabulary'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      practicePrompts: (json['practice_prompts'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      pedagogicalTheory: (json['pedagogical_theory'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      commonPitfalls: (json['common_pitfalls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      bookDrills: (json['book_drills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      rubricCriteria: (json['rubric_criteria'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isCompleted: isCompleted,
      isLocked: isLocked,
      masteryScore: masteryScore,
    );
  }

  CurriculumNode copyWith({
    String? id,
    String? title,
    String? cefrLevel,
    List<String>? prerequisites,
    List<String>? grammarRules,
    List<String>? targetVocabulary,
    List<String>? practicePrompts,
    List<String>? pedagogicalTheory,
    List<String>? commonPitfalls,
    List<String>? bookDrills,
    List<String>? rubricCriteria,
    bool? isCompleted,
    bool? isLocked,
    int? masteryScore,
  }) {
    return CurriculumNode(
      id: id ?? this.id,
      title: title ?? this.title,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      prerequisites: prerequisites ?? this.prerequisites,
      grammarRules: grammarRules ?? this.grammarRules,
      targetVocabulary: targetVocabulary ?? this.targetVocabulary,
      practicePrompts: practicePrompts ?? this.practicePrompts,
      pedagogicalTheory: pedagogicalTheory ?? this.pedagogicalTheory,
      commonPitfalls: commonPitfalls ?? this.commonPitfalls,
      bookDrills: bookDrills ?? this.bookDrills,
      rubricCriteria: rubricCriteria ?? this.rubricCriteria,
      isCompleted: isCompleted ?? this.isCompleted,
      isLocked: isLocked ?? this.isLocked,
      masteryScore: masteryScore ?? this.masteryScore,
    );
  }
}
