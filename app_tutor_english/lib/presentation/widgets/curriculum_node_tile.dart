import 'package:flutter/material.dart';
import '../../core/theme/gdg_colors.dart';
import '../../domain/models/curriculum_node.dart';

/// Card showing curriculum node details, CEFR level badge, mastery score, vocabulary chips and RAG insights
class CurriculumNodeTile extends StatefulWidget {
  final CurriculumNode node;
  final bool isSelected;
  final VoidCallback onSelect;

  const CurriculumNodeTile({
    super.key,
    required this.node,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  State<CurriculumNodeTile> createState() => _CurriculumNodeTileState();
}

class _CurriculumNodeTileState extends State<CurriculumNodeTile> {
  bool _isExpanded = false;

  Color _getLevelColor(String level) {
    switch (level.toUpperCase()) {
      case 'A1':
        return GDGColors.googleBlue;
      case 'A2':
        return GDGColors.googleGreen;
      case 'B1':
        return GDGColors.googleYellow;
      case 'B2':
        return const Color(0xFFE37400); // Amber/Orange
      case 'C1':
      case 'C2':
        return GDGColors.googleRed;
      default:
        return GDGColors.googleBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final levelColor = _getLevelColor(widget.node.cefrLevel);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? GDGColors.surfaceCardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isSelected
              ? GDGColors.googleBlue
              : (isDark
                  ? GDGColors.surfaceBorderDark
                  : GDGColors.surfaceBorderLight),
          width: widget.isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.isSelected
                ? GDGColors.googleBlue.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: widget.node.isLocked ? null : widget.onSelect,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: CEFR Badge + Active Target + Mastery Score / Lock Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: levelColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.node.cefrLevel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: levelColor,
                            ),
                          ),
                        ),
                        if (widget.isSelected) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  GDGColors.googleBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Active Target',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: GDGColors.googleBlue,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        if (widget.node.masteryScore > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: widget.node.masteryScore >= 70
                                  ? GDGColors.googleGreen
                                      .withValues(alpha: 0.15)
                                  : GDGColors.googleYellow
                                      .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Mastery: ${widget.node.masteryScore}%',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: widget.node.masteryScore >= 70
                                    ? GDGColors.googleGreen
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (widget.node.isCompleted)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: GDGColors.googleGreen,
                            size: 20,
                          )
                        else if (widget.node.isLocked)
                          const Icon(
                            Icons.lock_rounded,
                            color: GDGColors.textTertiaryLight,
                            size: 18,
                          )
                        else
                          IconButton(
                            icon: Icon(
                              _isExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: GDGColors.textTertiaryLight,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Node Title
                Text(
                  widget.node.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: widget.node.isLocked
                        ? GDGColors.textTertiaryLight
                        : (isDark
                            ? GDGColors.textPrimaryDark
                            : GDGColors.textPrimaryLight),
                  ),
                ),
                const SizedBox(height: 6),

                // Grammar rule summary
                if (widget.node.grammarRules.isNotEmpty)
                  Text(
                    widget.node.grammarRules.first,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? GDGColors.textSecondaryDark
                          : GDGColors.textSecondaryLight,
                    ),
                    maxLines: _isExpanded ? 10 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 10),

                // Vocabulary chips
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.node.targetVocabulary.take(4).map((word) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark
                            ? GDGColors.surfaceSubtleDark
                            : GDGColors.surfaceSubtleLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        word,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? GDGColors.textSecondaryDark
                              : GDGColors.textSecondaryLight,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Expanded RAG Knowledge View: Common Pitfalls & Drills
                if (_isExpanded) ...[
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: GDGColors.surfaceBorderLight),
                  const SizedBox(height: 10),

                  // Common pitfalls
                  if (widget.node.commonPitfalls.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 14, color: Color(0xFFD97706)),
                        const SizedBox(width: 4),
                        Text(
                          "Common Pitfalls to Avoid:",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? GDGColors.textPrimaryDark
                                : GDGColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...widget.node.commonPitfalls.map((pitfall) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 18, bottom: 3),
                        child: Text(
                          "• $pitfall",
                          style: const TextStyle(
                              fontSize: 12,
                              color: GDGColors.textSecondaryLight),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                  ],

                  // Recommended book drills
                  if (widget.node.bookDrills.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded,
                            size: 14, color: GDGColors.googleBlue),
                        const SizedBox(width: 4),
                        Text(
                          "Drills:",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? GDGColors.textPrimaryDark
                                : GDGColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...widget.node.bookDrills.map((drill) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 18, bottom: 3),
                        child: Text(
                          "• $drill",
                          style: const TextStyle(
                              fontSize: 12,
                              color: GDGColors.textSecondaryLight),
                        ),
                      );
                    }),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
