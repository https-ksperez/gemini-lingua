import '../models/cefr_level_progress.dart';
import '../models/curriculum_node.dart';

abstract class CurriculumRepository {
  Future<List<CurriculumNode>> getCurriculumNodes();
  Future<CurriculumNode?> getNodeById(String id);
  Future<void> recordSessionScore(String id, int score);
  Future<List<CefrLevelProgress>> getCefrProgress();
}
