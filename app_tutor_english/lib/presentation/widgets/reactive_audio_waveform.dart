import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/gdg_colors.dart';
import '../../domain/models/tutor_session_state.dart';

/// Central reactive audio visualizer featuring an animated 4-color Google gradient
class ReactiveAudioWaveform extends StatefulWidget {
  final double amplitude; // 0.0 to 1.0
  final VoiceState voiceState;
  final VoidCallback? onTap;

  const ReactiveAudioWaveform({
    super.key,
    required this.amplitude,
    required this.voiceState,
    this.onTap,
  });

  @override
  State<ReactiveAudioWaveform> createState() => _ReactiveAudioWaveformState();
}

class _ReactiveAudioWaveformState extends State<ReactiveAudioWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clampedAmp = widget.amplitude.clamp(0.08, 1.0);
    final isConnected = widget.voiceState == VoiceState.listening ||
        widget.voiceState == VoiceState.tutorSpeaking;
    final isTutorSpeaking = widget.voiceState == VoiceState.tutorSpeaking;

    return GestureDetector(
      onTap: widget.onTap,
      child: Center(
        child: SizedBox(
          width: 260,
          height: 260,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Glowing Ambient Ripple
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 190 + (clampedAmp * 60),
                height: 190 + (clampedAmp * 60),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isTutorSpeaking
                          ? GDGColors.googleBlue
                          : GDGColors.googleGreen)
                      .withValues(alpha: 0.08 + (clampedAmp * 0.12)),
                ),
              ),

              // Secondary Pulsing Ring
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 160 + (clampedAmp * 40),
                height: 160 + (clampedAmp * 40),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: GDGColors.googleYellow
                        .withValues(alpha: 0.3 + (clampedAmp * 0.4)),
                    width: 2,
                  ),
                ),
              ),

              // Rotating 4-Color Google Gradient Core Ring
              AnimatedBuilder(
                animation: _rotationController,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        GDGColors.googleBlue,
                        GDGColors.googleRed,
                        GDGColors.googleYellow,
                        GDGColors.googleGreen,
                        GDGColors.googleBlue,
                      ],
                    ),
                  ),
                ),
                builder: (context, child) {
                  return Transform.rotate(
                    angle:
                        isConnected ? _rotationController.value * 2 * pi : 0.0,
                    child: child,
                  );
                },
              ),

              // Center Orb (Surface Card)
              Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: _buildCenterIcon(),
                ),
              ),

              // Circular Wave Bars around the Orb
              if (isConnected)
                CustomPaint(
                  size: const Size(220, 220),
                  painter: _WaveformBarsPainter(
                    amplitude: clampedAmp,
                    isSpeaking: isTutorSpeaking,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterIcon() {
    switch (widget.voiceState) {
      case VoiceState.connecting:
      case VoiceState.reconnecting:
        return const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(GDGColors.googleBlue),
          ),
        );
      case VoiceState.tutorSpeaking:
        return const Icon(
          Icons.graphic_eq_rounded,
          size: 42,
          color: GDGColors.googleBlue,
        );
      case VoiceState.listening:
        return const Icon(
          Icons.mic_rounded,
          size: 44,
          color: GDGColors.googleGreen,
        );
      case VoiceState.error:
        return const Icon(
          Icons.error_outline_rounded,
          size: 40,
          color: GDGColors.googleRed,
        );
      case VoiceState.idle:
      case VoiceState.disconnected:
      default:
        return const Icon(
          Icons.mic_none_rounded,
          size: 44,
          color: GDGColors.textTertiaryLight,
        );
    }
  }
}

/// Custom painter for radial audio frequency bars
class _WaveformBarsPainter extends CustomPainter {
  final double amplitude;
  final bool isSpeaking;

  _WaveformBarsPainter({
    required this.amplitude,
    required this.isSpeaking,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const numBars = 32;
    const baseRadius = 74.0;

    final colors = [
      GDGColors.googleBlue,
      GDGColors.googleRed,
      GDGColors.googleYellow,
      GDGColors.googleGreen,
    ];

    for (int i = 0; i < numBars; i++) {
      final angle = (i / numBars) * 2 * pi;
      final barColor = colors[(i ~/ (numBars / 4)) % colors.length];

      // Pseudo-random frequency bar height modulation
      final barFactor = sin(i * 1.5 + (amplitude * 10)).abs();
      final barHeight = 6.0 + (amplitude * 24.0 * barFactor);

      final p1 = Offset(
        center.dx + baseRadius * cos(angle),
        center.dy + baseRadius * sin(angle),
      );
      final p2 = Offset(
        center.dx + (baseRadius + barHeight) * cos(angle),
        center.dy + (baseRadius + barHeight) * sin(angle),
      );

      final paint = Paint()
        ..color = barColor.withValues(alpha: 0.85)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformBarsPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.isSpeaking != isSpeaking;
  }
}
