import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/local_curriculum_repository.dart';
import '../../domain/models/cefr_level_progress.dart';
import '../../domain/models/curriculum_node.dart';
import '../../domain/repositories/curriculum_repository.dart';

final curriculumRepositoryProvider = Provider<CurriculumRepository>((ref) {
  return LocalCurriculumRepository();
});

/// Holds the list of curriculum nodes
final curriculumNodesProvider =
    FutureProvider<List<CurriculumNode>>((ref) async {
  final repo = ref.watch(curriculumRepositoryProvider);
  return repo.getCurriculumNodes();
});

/// Computes student progress across CEFR levels (A1, A2, B1, B2, C1)
final cefrProgressProvider =
    FutureProvider<List<CefrLevelProgress>>((ref) async {
  final repo = ref.watch(curriculumRepositoryProvider);
  return repo.getCefrProgress();
});

/// Tracks the actively selected curriculum node for practice
final activeNodeIdProvider =
    StateProvider<String?>((ref) => 'node_a1_pronouns_be');

/// Computes the currently active CurriculumNode object
final activeCurriculumNodeProvider = Provider<CurriculumNode?>((ref) {
  final nodesAsync = ref.watch(curriculumNodesProvider);
  final activeId = ref.watch(activeNodeIdProvider);

  return nodesAsync.when(
    data: (nodes) {
      if (nodes.isEmpty) return null;
      if (activeId == null) return nodes.first;
      try {
        return nodes.firstWhere((n) => n.id == activeId);
      } catch (_) {
        return nodes.first;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
