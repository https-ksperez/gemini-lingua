import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/gdg_colors.dart';
import '../providers/user_profile_provider.dart';

/// Step data for the guided tour
class _TourStep {
  final String emoji;
  final String title;
  final String description;
  final Color color;

  const _TourStep({
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
  });
}

/// First-use guided tour overlay — shown once after completing onboarding.
/// Explains each tab and key feature to the new user.
class OnboardingTourOverlay extends ConsumerStatefulWidget {
  const OnboardingTourOverlay({super.key});

  @override
  ConsumerState<OnboardingTourOverlay> createState() =>
      _OnboardingTourOverlayState();
}

class _OnboardingTourOverlayState extends ConsumerState<OnboardingTourOverlay> {
  int _step = 0;

  static const _steps = [
    _TourStep(
      emoji: '👋',
      title: '¡Bienvenido a tu Tutor de Inglés!',
      description:
          'Este es tu espacio de práctica personal, impulsado por Gemini Live AI. '
          'Déjame mostrarte cómo funciona en 4 pasos rápidos.',
      color: GDGColors.googleBlue,
    ),
    _TourStep(
      emoji: '📚',
      title: 'Ruta de Aprendizaje',
      description: 'Esta pantalla es tu camino Duolingo de A1 a C1. '
          'Selecciona un nivel, toca el nodo y presiona "Empezar Práctica Oral" '
          'para una sesión guiada con el tutor.',
      color: GDGColors.googleGreen,
    ),
    _TourStep(
      emoji: '💬',
      title: 'Conversación Libre',
      description: 'El segundo tab es tu espacio de conversación libre. '
          'No hay lecciones ni temas fijos — simplemente habla con el tutor de lo que quieras en inglés.',
      color: Color(0xFF9C27B0),
    ),
    _TourStep(
      emoji: '📊',
      title: 'Tu Progreso',
      description:
          'El tercer tab muestra tu historial de sesiones, puntuaciones y retroalimentación de las lecciones que has completado.',
      color: GDGColors.googleRed,
    ),
    _TourStep(
      emoji: '⚙️',
      title: 'Configuración',
      description:
          'Usa el ícono de engranaje (⚙️) en la pantalla principal para '
          'cambiar tu nombre, API key, voz del tutor y nivel de inglés.',
      color: Color(0xFFF57C00),
    ),
  ];

  void _next() {
    if (_step < _steps.length - 1) {
      setState(() => _step++);
    } else {
      ref.read(userProfileProvider.notifier).completeTour();
    }
  }

  void _skip() {
    ref.read(userProfileProvider.notifier).completeTour();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_step];
    final isLast = _step == _steps.length - 1;

    return Material(
      color: Colors.black54,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 440),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Step dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_steps.length, (i) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _step ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _step
                                ? step.color
                                : const Color(0xFFDEDEDE),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 24),

                    // Emoji icon
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: step.color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(step.emoji,
                            style: const TextStyle(fontSize: 38)),
                      ),
                    ).animate(key: ValueKey(_step)).scale(
                          begin: const Offset(0.7, 0.7),
                          end: const Offset(1.0, 1.0),
                          duration: 300.ms,
                          curve: Curves.elasticOut,
                        ),

                    const SizedBox(height: 20),

                    // Title
                    Text(
                      step.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    )
                        .animate(key: ValueKey('title_$_step'))
                        .fadeIn(duration: 300.ms),

                    const SizedBox(height: 12),

                    // Description
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: GDGColors.textSecondaryLight,
                        height: 1.5,
                      ),
                    )
                        .animate(key: ValueKey('desc_$_step'))
                        .fadeIn(duration: 350.ms, delay: 80.ms),

                    const SizedBox(height: 28),

                    // CTA button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: step.color,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _next,
                        child: Text(
                          isLast ? '¡Empecemos! 🚀' : 'Siguiente →',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Skip
                    if (!isLast)
                      TextButton(
                        onPressed: _skip,
                        child: const Text(
                          'Saltar tour',
                          style: TextStyle(
                              color: GDGColors.textTertiaryLight, fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
