import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/gdg_colors.dart';
import '../../core/utils/cefr_utils.dart';
import '../../domain/models/curriculum_node.dart';
import '../../domain/models/tutor_session_state.dart';
import '../providers/live_tutor_provider.dart';
import '../screens/live_tutor_screen.dart';
import 'google_pill_button.dart';

/// Duolingo-style Bottom Sheet modal showing topic details, vocabulary chips and instant practice CTA
class DuolingoUnitModal extends ConsumerWidget {
  final CurriculumNode node;
  final VoidCallback? onStartPractice;

  const DuolingoUnitModal({
    super.key,
    required this.node,
    this.onStartPractice,
  });

  static Future<void> show(BuildContext context, CurriculumNode node,
      {VoidCallback? onStart}) async {
    final navigator = Navigator.of(context);
    final start = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DuolingoUnitModal(node: node),
    );
    if (start != true || !context.mounted) return;
    onStart?.call();
    await navigator.push(MaterialPageRoute(
        builder: (_) => LiveTutorScreen(
            isFullScreenSession: true, lesson: node, autoStart: true)));
  }

  Color _getLevelColor(String level) => CefrUtils.getLevelColor(level);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveTutorProvider);
    final occupied = state.isConnected ||
        state.voiceState == VoiceState.connecting ||
        state.voiceState == VoiceState.evaluating;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final levelColor = _getLevelColor(node.cefrLevel);

    return SafeArea(
        child: SingleChildScrollView(
            child: Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      decoration: BoxDecoration(
        color: isDark ? GDGColors.surfaceCardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isDark
                    ? GDGColors.surfaceSubtleDark
                    : GDGColors.surfaceBorderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Level Badge & Unit Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: levelColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'CEFR ${node.cefrLevel} • Nivel ${node.cefrLevel == 'A1' ? 'Esencial' : (node.cefrLevel == 'A2' ? 'Práctico' : 'Funcional')}',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: levelColor),
                ),
              ),
              if (node.masteryScore > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (node.masteryScore >= 70
                            ? GDGColors.googleGreen
                            : GDGColors.googleYellow)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        node.masteryScore >= 70
                            ? Icons.star_rounded
                            : Icons.star_half_rounded,
                        size: 16,
                        color: node.masteryScore >= 70
                            ? GDGColors.googleGreen
                            : const Color(0xFFB45309),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Maestría: ${node.masteryScore}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: node.masteryScore >= 70
                              ? GDGColors.googleGreen
                              : const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Unit Title
          Text(
            node.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),

          // Pedagogical summary in Spanish
          Text(
            node.grammarRules.isNotEmpty
                ? node.grammarRules.first
                : 'Aprende a comunicarte con naturalidad en situaciones cotidianas.',
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? GDGColors.textSecondaryDark
                  : GDGColors.textSecondaryLight,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Target Vocabulary Section
          if (node.targetVocabulary.isNotEmpty) ...[
            const Text(
              'Palabras que practicarás',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: node.targetVocabulary.take(6).map((word) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? GDGColors.surfaceSubtleDark
                        : GDGColors.surfaceSubtleLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.label_outline_rounded,
                          size: 14, color: GDGColors.googleBlue),
                      const SizedBox(width: 6),
                      Text(
                        word,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Common pitfall to avoid
          if (node.commonPitfalls.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7), // Warm light amber
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates_rounded,
                      color: Color(0xFFD97706), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Una pista: ${node.commonPitfalls.first}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF92400E),
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          if (occupied)
            const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                    'Termina la conversación actual antes de comenzar otra lección.')),
          // Start Practice CTA
          GooglePillButton(
            label:
                node.isLocked ? 'Lección Bloqueada' : '¡Empezar Práctica Oral!',
            icon: node.isLocked ? Icons.lock_rounded : Icons.mic_rounded,
            variant: node.isLocked
                ? PillButtonVariant.outline
                : PillButtonVariant.primary,
            onPressed: node.isLocked || occupied
                ? null
                : () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    )));
  }
}
