import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/curriculum_node.dart';
import '../../domain/models/session_feedback_report.dart';
import '../../domain/models/tutor_session_state.dart';
import '../providers/curriculum_provider.dart';
import '../providers/live_tutor_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/conversation_preparation.dart';
import '../widgets/reactive_audio_waveform.dart';
import 'learning_loading_screen.dart';
import 'settings_screen.dart';
import '../widgets/speech_speed_control.dart';
import '../../domain/models/vocabulary_category.dart';

class LiveTutorScreen extends ConsumerStatefulWidget {
  final bool isFullScreenSession;
  final bool isFreeMode;
  final bool autoStart;
  final CurriculumNode? lesson;
  final VocabularyCategory? vocabulary;
  const LiveTutorScreen({
    super.key,
    this.isFullScreenSession = false,
    this.isFreeMode = false,
    this.autoStart = false,
    this.lesson,
    this.vocabulary,
  });
  @override
  ConsumerState<LiveTutorScreen> createState() => _LiveTutorScreenState();
}

class _LiveTutorScreenState extends ConsumerState<LiveTutorScreen> {
  bool _initializing = false;
  bool _exiting = false;
  @override
  void initState() {
    super.initState();
    _initializing = widget.autoStart;
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_exiting) _begin();
      });
    }
  }

  Future<void> _begin() async {
    if (_exiting) return;
    setState(() => _initializing = true);
    try {
      await ref.read(userProfileProvider.notifier).ready;
      if (!mounted || _exiting) return;
      final tutor = ref.read(liveTutorProvider.notifier);
      final node = widget.lesson ?? ref.read(activeCurriculumNodeProvider);
      if (widget.isFreeMode) {
        await tutor.startFreeSession(vocabulary: widget.vocabulary);
      } else if (node != null && !node.isLocked) {
        ref.read(activeNodeIdProvider.notifier).state = node.id;
        await tutor.startSession(node);
      }
    } finally {
      if (mounted) setState(() => _initializing = false);
    }
  }

  void _cancelStart() {
    _exiting = true;
    ref.read(liveTutorProvider.notifier).cancelSession();
    if (widget.isFullScreenSession && Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      setState(() {
        _exiting = false;
        _initializing = false;
      });
    }
  }

  Future<void> _finish() async {
    await ref.read(liveTutorProvider.notifier).endSession();
  }

  Future<void> _showReport(SessionFeedbackReport report) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          !report.isEvaluated
              ? 'Evaluación no disponible'
              : report.isPassed
              ? '¡Lección superada!'
              : 'Cada intento cuenta',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.isEvaluated)
                Text(
                  'Puntuación: ${report.overallScore}%',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              const SizedBox(height: 16),
              Text(report.tutorSummary),
              for (final strength in report.strengths) Text('✓ $strength'),
              for (final area in report.areasForImprovement) Text('• $area'),
              if (report.recommendedBookDrills.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(report.recommendedBookDrills.first),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Continuar')),
        ],
      ),
    );
  }

  String _status(VoiceState state, bool muted) {
    if (state == VoiceState.responseDelayed) {
      return 'La respuesta está tardando. Puedes esperar o pedir que continúe.';
    }
    if (state == VoiceState.waitingReply) {
      return 'Tu tutor está preparando la respuesta…';
    }
    if (state == VoiceState.reconnecting) {
      return 'Se cortó la conexión. Recuperando la conversación…';
    }
    if (muted && state != VoiceState.tutorSpeaking) {
      return 'Micrófono silenciado';
    }
    return switch (state) {
      VoiceState.connecting => 'Preparando tu conversación…',
      VoiceState.evaluating => 'Preparando tus resultados…',
      VoiceState.listening => 'Te escucho. Habla con naturalidad.',
      VoiceState.tutorSpeaking => 'Tu tutor está hablando…',
      VoiceState.error => 'No se pudo conectar',
      _ => 'Todo listo para practicar',
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(liveTutorProvider.select((s) => s.lastReport), (previous, next) {
      if (next != null && next != previous && !widget.isFreeMode) {
        _showReport(next);
      }
    });
    // Transcriptions remain internal to assessment, never part of this view.
    ref.watch(liveTutorProvider.select((s) => (s.voiceState, s.isMuted, s.errorMessage)));
    final state = ref.read(liveTutorProvider);
    final profile = ref.watch(userProfileProvider);
    final node = widget.lesson ?? ref.watch(activeCurriculumNodeProvider);
    final busy =
        _initializing ||
        state.voiceState == VoiceState.connecting ||
        state.voiceState == VoiceState.evaluating;
    final active = state.isConnected || busy;
    final title =
        widget.vocabulary?.title ??
        (widget.isFreeMode ? 'Conversemos' : node?.title ?? 'Práctica de inglés');

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        _exiting = true;
        if (state.voiceState == VoiceState.connecting || _initializing || state.isConnected) {
          ref.read(liveTutorProvider.notifier).cancelSession();
        }
      },
      child: !widget.isFreeMode && (_initializing || state.voiceState == VoiceState.connecting)
          ? LearningLoadingScreen(
              title: 'Tu tutor está preparando la lección…',
              nativeLanguage: profile.nativeLanguage,
              onCancel: _cancelStart,
            )
          : Scaffold(
              appBar: AppBar(
                title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                actions: [
                  IconButton(
                    tooltip: 'Idioma, voz y preferencias',
                    onPressed: active
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsScreen()),
                          ),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Chip(
                                    avatar: const Icon(Icons.school_outlined, size: 18),
                                    label: Text(
                                      widget.isFreeMode
                                          ? profile.startingLevel
                                          : node?.cefrLevel ?? 'A1',
                                    ),
                                  ),
                                  Chip(
                                    avatar: const Icon(
                                      Icons.record_voice_over_outlined,
                                      size: 18,
                                    ),
                                    label: Text(profile.selectedVoice),
                                  ),
                                  const Chip(label: Text('Objetivo: inglés')),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SpeechSpeedControl(
                                value: profile.speechSpeed,
                                onChanged: ref.read(liveTutorProvider.notifier).setSpeechSpeed,
                              ),
                              const SizedBox(height: 16),
                              if (!active && widget.isFreeMode && widget.vocabulary == null)
                                const ConversationPreparation()
                              else if (!active) ...[
                                Text(
                                  'Habla, prueba, aprende.',
                                  style: Theme.of(context).textTheme.headlineMedium,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Recibirás instrucciones en ${profile.nativeLanguage} y practicarás con ejemplos en inglés.',
                                ),
                              ] else ...[
                                const SizedBox(height: 24),
                                RepaintBoundary(
                                  child: Consumer(
                                    builder: (context, ref, _) {
                                      final amplitude = ref.watch(
                                        liveTutorProvider.select((s) => s.audioAmplitude),
                                      );
                                      return ReactiveAudioWaveform(
                                        amplitude: amplitude,
                                        voiceState: state.voiceState,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Center(
                                  child: Text(
                                    _status(state.voiceState, state.isMuted),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'Tómate tu tiempo. Esperaré 2 segundos de pausa.',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                if (!widget.isFreeMode) ...[
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Para recibir una evaluación, responde en inglés al menos tres veces con frases distintas sobre esta lección.',
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                const SizedBox(height: 32),
                                if (state.isConnected)
                                  Center(
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        ActionChip(
                                          avatar: const Icon(Icons.help_outline, size: 18),
                                          label: const Text('No entiendo'),
                                          onPressed: state.voiceState == VoiceState.listening
                                              ? () => ref
                                                    .read(liveTutorProvider.notifier)
                                                    .requestClarification()
                                              : null,
                                        ),
                                        ActionChip(
                                          label: const Text('Más despacio'),
                                          onPressed: () => ref
                                              .read(liveTutorProvider.notifier)
                                              .setSpeechSpeed(
                                                profile.speechSpeed > 1
                                                    ? 1
                                                    : profile.speechSpeed > 0.85
                                                    ? 0.85
                                                    : 0.75,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                              if (state.errorMessage != null) ...[
                                const SizedBox(height: 24),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.wifi_off_rounded,
                                          color: Theme.of(context).colorScheme.error,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(state.errorMessage!, textAlign: TextAlign.center),
                                        TextButton(
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const SettingsDetailScreen(
                                                section: ProfileSection.connection,
                                              ),
                                            ),
                                          ),
                                          child: const Text('Revisar conexión del tutor'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (state.voiceState == VoiceState.responseDelayed)
                          TextButton.icon(
                            onPressed: ref.read(liveTutorProvider.notifier).continueResponse,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text("Continuar respuesta"),
                          ),
                        if (state.voiceState == VoiceState.listening && !state.isMuted)
                          TextButton.icon(
                            onPressed: () =>
                                ref.read(liveTutorProvider.notifier).finishUserTurn(),
                            icon: const Icon(Icons.send_rounded),
                            label: const Text('Ya terminé'),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 56),
                                  ),
                                  onPressed: busy
                                      ? null
                                      : state.isConnected
                                      ? _finish
                                      : _begin,
                                  icon: Icon(
                                    state.isConnected
                                        ? Icons.check_rounded
                                        : Icons.mic_rounded,
                                  ),
                                  label: Text(
                                    busy
                                        ? _status(state.voiceState, false)
                                        : state.isConnected
                                        ? (widget.isFreeMode
                                              ? 'Terminar conversación'
                                              : 'Terminar y ver resultados')
                                        : state.voiceState == VoiceState.error
                                        ? 'Reintentar'
                                        : 'Empezar a hablar',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              if (state.isConnected) ...[
                                const SizedBox(width: 12),
                                IconButton.filledTonal(
                                  tooltip: state.isMuted
                                      ? 'Activar micrófono'
                                      : 'Silenciar micrófono',
                                  onPressed: () =>
                                      ref.read(liveTutorProvider.notifier).toggleMute(),
                                  icon: Icon(
                                    state.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
