/// Represents student progress and mastery within a specific CEFR level
class CefrLevelProgress {
  final String level; // "A1", "A2", "B1", "B2", "C1"
  final int totalNodes;
  final int completedNodes;
  final double averageScore;
  final bool isUnlocked;

  const CefrLevelProgress({
    required this.level,
    required this.totalNodes,
    required this.completedNodes,
    required this.averageScore,
    required this.isUnlocked,
  });

  double get percentage =>
      totalNodes > 0 ? (completedNodes / totalNodes) * 100 : 0.0;
  bool get isMastered => completedNodes == totalNodes && totalNodes > 0;
}
