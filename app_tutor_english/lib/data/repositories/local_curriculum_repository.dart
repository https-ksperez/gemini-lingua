import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/cefr_level_progress.dart';
import '../../domain/models/curriculum_node.dart';
import '../../domain/repositories/curriculum_repository.dart';

class LocalCurriculumRepository implements CurriculumRepository {
  List<CurriculumNode>? _cachedNodes;
  final Set<String> _completedNodeIds = {};
  final Map<String, int> _nodeScores = {};

  Future<void>? _loaded;
  Future<void> _loadScores() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final data =
          jsonDecode(prefs.getString("tutor_curriculum_scores") ?? "{}")
              as Map<String, dynamic>;
      for (final entry in data.entries) {
        final score = (entry.value as num).toInt().clamp(0, 100);
        _nodeScores[entry.key] = score;
        if (score >= 70) _completedNodeIds.add(entry.key);
      }
    } catch (_) {
      /* Ignore malformed local scores. */
    }
  }

  @override
  Future<List<CurriculumNode>> getCurriculumNodes() async {
    await (_loaded ??= _loadScores());
    if (_cachedNodes != null) {
      return _computeLockStatus(_cachedNodes!);
    }

    try {
      final jsonString = await rootBundle.loadString(AppConstants.curriculumAssetPath);
      final dynamic decoded = json.decode(jsonString);
      final List<dynamic> rawNodes = decoded['nodes'] as List<dynamic>? ?? [];

      final nodes = rawNodes.map((item) {
        return CurriculumNode.fromJson(item as Map<String, dynamic>);
      }).toList();

      _cachedNodes = nodes;
      return _computeLockStatus(nodes);
    } catch (e) {
      return _computeLockStatus(_getHardcodedFallback());
    }
  }

  @override
  Future<CurriculumNode?> getNodeById(String id) async {
    final nodes = await getCurriculumNodes();
    try {
      return nodes.firstWhere((node) => node.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> recordSessionScore(String id, int score) async {
    await (_loaded ??= _loadScores());
    final best = max(_nodeScores[id] ?? 0, score.clamp(0, 100));
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
      "tutor_curriculum_scores",
      jsonEncode({..._nodeScores, id: best}),
    )) {
      await prefs.reload();
      throw StateError('No se pudo guardar el progreso.');
    }
    _nodeScores[id] = best;
    if (best >= 70) _completedNodeIds.add(id);
  }

  @override
  Future<List<CefrLevelProgress>> getCefrProgress() async {
    final nodes = await getCurriculumNodes();
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

    final List<CefrLevelProgress> progressList = [];

    for (final level in levels) {
      final levelNodes = nodes.where((n) => n.cefrLevel.toUpperCase() == level).toList();
      final total = levelNodes.length;
      if (total == 0) continue;

      final completed = levelNodes.where((n) => _completedNodeIds.contains(n.id)).length;
      final scores = levelNodes
          .where((n) => _nodeScores.containsKey(n.id))
          .map((n) => _nodeScores[n.id]!)
          .toList();

      final avgScore = scores.isNotEmpty
          ? scores.reduce((a, b) => a + b) / scores.length
          : 0.0;

      final isUnlocked = levelNodes.any((node) => !node.isLocked) || completed > 0;

      progressList.add(
        CefrLevelProgress(
          level: level,
          totalNodes: total,
          completedNodes: completed,
          averageScore: avgScore,
          isUnlocked: isUnlocked,
        ),
      );
    }

    return progressList;
  }

  List<CurriculumNode> _computeLockStatus(List<CurriculumNode> nodes) {
    return nodes.map((node) {
      final isCompleted = _completedNodeIds.contains(node.id);
      final score = _nodeScores[node.id] ?? 0;

      final bool isLocked;
      if (node.prerequisites.isEmpty) {
        isLocked = false;
      } else {
        // Must have completed all prerequisite nodes
        isLocked = !node.prerequisites.every(
          (prereqId) => _completedNodeIds.contains(prereqId),
        );
      }

      return node.copyWith(isCompleted: isCompleted, isLocked: isLocked, masteryScore: score);
    }).toList();
  }

  List<CurriculumNode> _getHardcodedFallback() {
    return [
      const CurriculumNode(
        id: 'unit_1_introductions',
        title: 'Essential Introductions & Social Icebreakers',
        cefrLevel: 'A1',
        prerequisites: [],
        grammarRules: [
          "Present simple of 'to be' (am, is, are)",
          "Subject pronouns & possessive adjectives",
          "Spoken contractions (I'm, you're)",
        ],
        targetVocabulary: [
          'introduce',
          'background',
          'software engineer',
          'developer',
          'pleasure to meet you',
          'tech stack',
        ],
        practicePrompts: [
          'Hello! Introduce yourself to a fellow developer at a GDG meetup.',
          'Ask a peer three polite questions about their tech background.',
        ],
        pedagogicalTheory: [
          "Pronouns substitute for nouns to avoid repetition in spoken discourse.",
          "Contractions are mandatory in casual spoken English to sound natural.",
        ],
        commonPitfalls: [
          "Saying 'I have 20 years' instead of 'I am 20 years old'.",
          "Forgetting the verb to be: 'He developer' instead of 'He is a developer'.",
        ],
        bookDrills: [
          "Drill 1A: Introduce your desk partner using 3 object pronouns.",
          "Drill 1B: Rapid inversion drill (You are ready -> Are you ready?).",
        ],
        rubricCriteria: [
          "Correct verb 'to be' agreement in 100% of turns.",
          "Natural use of contractions.",
        ],
        isCompleted: false,
        isLocked: false,
        masteryScore: 0,
      ),
    ];
  }
}
