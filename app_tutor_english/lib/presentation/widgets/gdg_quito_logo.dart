import 'package:flutter/material.dart';

/// Original vector mark: developer brackets surrounding the Quito mountain skyline.
class GdgQuitoLogo extends StatelessWidget {
  final bool compact;
  const GdgQuitoLogo({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Google Developers Group Quito',
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CustomPaint(
              size: Size(compact ? 92 : 160, compact ? 60 : 104),
              painter: _QuitoMark()),
          if (!compact) ...[
            const SizedBox(height: 20),
            Text('Google Developers Group',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('QUITO',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 5)),
          ],
        ]),
      );
}

class _QuitoMark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160, size.height / 104);
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        Path()
          ..moveTo(43, 18)
          ..lineTo(12, 50),
        stroke(const Color(0xFFEA4335), 12));
    canvas.drawPath(
        Path()
          ..moveTo(12, 54)
          ..lineTo(43, 86),
        stroke(const Color(0xFF4285F4), 12));
    canvas.drawPath(
        Path()
          ..moveTo(117, 18)
          ..lineTo(148, 50),
        stroke(const Color(0xFF34A853), 12));
    canvas.drawPath(
        Path()
          ..moveTo(148, 54)
          ..lineTo(117, 86),
        stroke(const Color(0xFFFBBC05), 12));
    canvas.drawPath(
        Path()
          ..moveTo(49, 70)
          ..lineTo(72, 36)
          ..lineTo(88, 57)
          ..lineTo(99, 46)
          ..lineTo(113, 70),
        stroke(const Color(0xFF4285F4), 5));
    canvas.drawCircle(
        const Offset(99, 29), 6, Paint()..color = const Color(0xFFFBBC05));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
