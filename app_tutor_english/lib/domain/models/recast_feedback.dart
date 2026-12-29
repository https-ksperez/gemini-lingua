enum RecastType {
  grammar,
  vocabulary,
  pronunciation,
  encouragement,
}

/// Real-time pedagogical recast feedback shown floating over the voice visualizer
class RecastFeedback {
  final String id;
  final String learnerUtterance;
  final String recastCorrection;
  final String? highlightedWord;
  final String? explanation;
  final RecastType type;
  final DateTime timestamp;

  const RecastFeedback({
    required this.id,
    required this.learnerUtterance,
    required this.recastCorrection,
    this.highlightedWord,
    this.explanation,
    this.type = RecastType.grammar,
    required this.timestamp,
  });

  factory RecastFeedback.sample({
    required String learnerUtterance,
    required String recastCorrection,
    String? highlightedWord,
    String? explanation,
    RecastType type = RecastType.grammar,
  }) {
    return RecastFeedback(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      learnerUtterance: learnerUtterance,
      recastCorrection: recastCorrection,
      highlightedWord: highlightedWord,
      explanation: explanation,
      type: type,
      timestamp: DateTime.now(),
    );
  }
}
