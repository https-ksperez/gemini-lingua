import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/gdg_colors.dart';
import '../../core/utils/cefr_utils.dart';
import '../providers/curriculum_provider.dart';
import '../providers/live_tutor_provider.dart';

/// Review & Progress screen tracking RAG session feedback, CEFR mastery, and recasting logs
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tutorState = ref.watch(liveTutorProvider);
    final cefrProgressAsync = ref.watch(cefrProgressProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final latestReport = tutorState.lastReport;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tu progreso',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              'Lo que has aprendido, paso a paso',
              style:
                  TextStyle(fontSize: 12, color: GDGColors.textTertiaryLight),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. CEFR Level Mastery Progress Tracker
            const Text(
              'Tu avance por nivel',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),

            cefrProgressAsync.when(
              data: (progressList) {
                return Column(
                  children: progressList.map((prog) {
                    final color = _getLevelColor(prog.level);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            isDark ? GDGColors.surfaceCardDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: GDGColors.surfaceBorderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      prog.level,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${prog.completedNodes} of ${prog.totalNodes} Nodes Mastered',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              Text(
                                '${prog.percentage.toInt()}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: prog.totalNodes > 0
                                  ? (prog.completedNodes / prog.totalNodes)
                                  : 0.0,
                              backgroundColor: isDark
                                  ? GDGColors.surfaceSubtleDark
                                  : GDGColors.surfaceSubtleLight,
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 20),

            // 2. Latest Session RAG Feedback Report
            const Text(
              'Tu última práctica',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),

            if (latestReport != null && !latestReport.isEvaluated)
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(latestReport.tutorSummary)),
            if (latestReport != null && latestReport.isEvaluated) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? GDGColors.surfaceCardDark : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: latestReport.isPassed
                        ? GDGColors.googleGreen.withValues(alpha: 0.5)
                        : GDGColors.googleYellow.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                latestReport.nodeTitle,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Evaluated at CEFR level ${latestReport.cefrLevel}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: GDGColors.textTertiaryLight),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: (latestReport.isPassed
                                    ? GDGColors.googleGreen
                                    : GDGColors.googleYellow)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                latestReport.isPassed
                                    ? Icons.verified_rounded
                                    : Icons.star_half_rounded,
                                size: 16,
                                color: latestReport.isPassed
                                    ? GDGColors.googleGreen
                                    : const Color(0xFFB45309),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${latestReport.overallScore}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: latestReport.isPassed
                                      ? GDGColors.googleGreen
                                      : const Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Score Breakdown: Grammar, Vocabulary, Fluency
                    Row(
                      children: [
                        _buildSubMetric(
                            'Gramática',
                            '${latestReport.grammarScore}%',
                            GDGColors.googleBlue),
                        const SizedBox(width: 8),
                        _buildSubMetric(
                            'Vocabulario',
                            '${latestReport.vocabularyScore}%',
                            GDGColors.googleGreen),
                        const SizedBox(width: 8),
                        _buildSubMetric(
                            'Fluidez',
                            '${latestReport.fluencyScore}%',
                            GDGColors.googleYellow),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Tutor Evaluation Summary
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? GDGColors.surfaceSubtleDark
                            : GDGColors.surfaceSubtleLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.psychology_rounded,
                              size: 18, color: GDGColors.googleBlue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              latestReport.tutorSummary,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? GDGColors.textPrimaryDark
                                    : GDGColors.textPrimaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Recommended Drills
                    if (latestReport.recommendedBookDrills.isNotEmpty) ...[
                      const Row(
                        children: [
                          Icon(Icons.menu_book_rounded,
                              size: 16, color: GDGColors.googleBlue),
                          SizedBox(width: 6),
                          Text(
                            'Recommended Drills:',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...latestReport.recommendedBookDrills.map((drill) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 22, bottom: 4),
                          child: Text(
                            '• $drill',
                            style: const TextStyle(
                                fontSize: 12,
                                color: GDGColors.textSecondaryLight),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? GDGColors.surfaceCardDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: GDGColors.surfaceBorderLight),
                ),
                child: const Center(
                  child: Text(
                    'No session evaluated yet. Complete a voice session to generate your evaluation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13, color: GDGColors.textTertiaryLight),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // 3. Recast Feedback Feed
            const Text(
              'Recasting Corrections Log',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),

            if (tutorState.recastHistory.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? GDGColors.surfaceCardDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: GDGColors.surfaceBorderLight),
                ),
                child: const Center(
                  child: Text(
                    'No recasting corrections recorded yet.',
                    style: TextStyle(
                        fontSize: 13, color: GDGColors.textTertiaryLight),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tutorState.recastHistory.length,
                itemBuilder: (context, index) {
                  final item = tutorState.recastHistory[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? GDGColors.surfaceCardDark : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: GDGColors.surfaceBorderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.close_rounded,
                                size: 14, color: GDGColors.googleRed),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.learnerUtterance,
                                style: const TextStyle(
                                    fontSize: 13, fontStyle: FontStyle.italic),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.check_rounded,
                                size: 14, color: GDGColors.googleGreen),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.recastCorrection,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: GDGColors.googleGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubMetric(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: color),
            ),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11, color: GDGColors.textTertiaryLight),
            ),
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(String level) => CefrUtils.getLevelColor(level);
}
