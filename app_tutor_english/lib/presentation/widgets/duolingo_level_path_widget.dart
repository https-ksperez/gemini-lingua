import 'package:flutter/material.dart';
import '../../core/utils/cefr_utils.dart';
import '../../domain/models/curriculum_node.dart';
import 'duolingo_unit_modal.dart';

class DuolingoLevelPathWidget extends StatelessWidget {
  final List<CurriculumNode> nodes;
  final String? activeNodeId;
  final void Function(CurriculumNode) onSelectNode;
  const DuolingoLevelPathWidget(
      {super.key,
      required this.nodes,
      required this.activeNodeId,
      required this.onSelectNode});

  double _offset(int index) => const [0.0, -56.0, 0.0, 56.0][index % 4];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      itemCount: nodes.length,
      itemBuilder: (context, index) {
        final node = nodes[index];
        final color = CefrUtils.getLevelColor(node.cefrLevel);
        final completed = node.isCompleted;
        final selected = node.id == activeNodeId && !node.isLocked;
        final sectionStart =
            index == 0 || nodes[index - 1].cefrLevel != node.cefrLevel;
        final sectionEnd = index == nodes.length - 1 ||
            nodes[index + 1].cefrLevel != node.cefrLevel;
        final levelNodes =
            nodes.where((n) => n.cefrLevel == node.cefrLevel).toList();
        final done = levelNodes.where((n) => n.isCompleted).length;
        final buttonColor =
            node.isLocked ? colors.surfaceContainerHighest : color;
        return Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(children: [
            if (sectionStart)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 20, bottom: 28),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(CefrUtils.getLevelIcon(node.cefrLevel),
                            color: color, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(
                                '${node.cefrLevel} · ${CefrUtils.getLevelLabel(node.cefrLevel)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800))),
                      ]),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: done / levelNodes.length,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(10),
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.15),
                      ),
                      const SizedBox(height: 8),
                      Text(
                          '$done de ${levelNodes.length} lecciones completadas'),
                    ]),
              ),
            Transform.translate(
                offset: Offset(_offset(index), 0),
                child: SizedBox(
                  width: 176,
                  child: Column(children: [
                    if (selected)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(completed ? 'REPASAR' : 'SIGUE AQUÍ',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w900)),
                      ),
                    Semantics(
                      button: true,
                      label: node.title +
                          (node.isLocked
                              ? ', bloqueada'
                              : completed
                                  ? ', completada'
                                  : ', disponible'),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: selected ? color : Colors.transparent,
                              width: 3),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: node.isLocked
                                      ? colors.outlineVariant
                                      : Color.lerp(color, Colors.black, .24)!,
                                  offset: const Offset(0, 6))
                            ],
                          ),
                          child: Material(
                            color: buttonColor,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => DuolingoUnitModal.show(context, node,
                                  onStart: () => onSelectNode(node)),
                              child: SizedBox(
                                  width: 76,
                                  height: 76,
                                  child: Icon(
                                    node.isLocked
                                        ? Icons.lock_rounded
                                        : completed
                                            ? Icons.check_rounded
                                            : Icons.mic_rounded,
                                    size: 34,
                                    color: node.isLocked
                                        ? colors.onSurfaceVariant
                                        : Colors.white,
                                  )),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(node.title,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    if (node.masteryScore > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('${node.masteryScore}% de dominio',
                            style: Theme.of(context).textTheme.labelSmall),
                      ),
                  ]),
                )),
            if (!sectionEnd)
              CustomPaint(
                size: const Size(560, 48),
                painter: _PathConnector(
                    _offset(index),
                    _offset(index + 1),
                    completed
                        ? color.withValues(alpha: .5)
                        : colors.outlineVariant),
              ),
            if (sectionEnd)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Icon(Icons.emoji_events_rounded,
                    size: 40,
                    color: done == levelNodes.length
                        ? color
                        : colors.outlineVariant),
              ),
          ]),
        ));
      },
    );
  }
}

class _PathConnector extends CustomPainter {
  final double from;
  final double to;
  final Color color;
  _PathConnector(this.from, this.to, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2 + from, 4)
      ..cubicTo(size.width / 2 + from, size.height / 2, size.width / 2 + to,
          size.height / 2, size.width / 2 + to, size.height - 4);
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant _PathConnector old) =>
      old.from != from || old.to != to || old.color != color;
}
