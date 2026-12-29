import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/gemini_live_audio_service.dart';
import '../../domain/models/learner_memory.dart';
import '../../domain/tutor_policy.dart';
import '../../domain/models/tutor_session_state.dart';
import '../providers/user_profile_provider.dart';

class IntroductionScreen extends ConsumerStatefulWidget {
  const IntroductionScreen({super.key});
  @override
  ConsumerState<IntroductionScreen> createState() => _IntroductionScreenState();
}

class _IntroductionScreenState extends ConsumerState<IntroductionScreen> {
  final _answer = TextEditingController();
  final Map<String, String> _answers = {};
  late final GeminiLiveAudioService _voice;
  int _step = 0;
  VoiceState _state = VoiceState.disconnected;
  String _subtitle = '';
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _answers.addAll(ref.read(userProfileProvider).learnerMemory);
    _answer.text = _answers[LearnerMemory.keys.first] ?? '';
    _voice = GeminiLiveAudioService(
      onStateChanged: (value) {
        if (mounted) setState(() => _state = value);
      },
      onAmplitudeChanged: (_) {},
      onRecastReceived: (_) {},
      onTranscriptReceived: (text) {
        if (!mounted) return;
        if (text.startsWith('🎤 ')) {
          _answer.text = '${_answer.text} ${text.substring(3)}'.trim();
          _answer.selection = TextSelection.collapsed(offset: _answer.text.length);
        } else {
          setState(() => _subtitle = text.replaceFirst('🎓 ', ''));
        }
      },
      onError: (error) {
        if (mounted) setState(() => _error = error);
      },
    );
  }

  Future<void> _connect() async {
    final profile = ref.read(userProfileProvider);
    setState(() {
      _error = null;
      _subtitle = '';
    });
    _voice.setVoice(profile.selectedVoice);
    _voice.setSpeechSpeed(profile.speechSpeed);
    _voice.setUserInfo(username: profile.username, nativeLanguage: profile.nativeLanguage);
    await _voice.connectIntroduction(question: LearnerMemory.questions[_step]);
  }

  Future<void> _next() async {
    if (_saving) return;
    if (_answer.text.trim().isEmpty) {
      setState(() => _error = 'Responde o pulsa «Prefiero no responder».');
      return;
    }
    if (TutorPolicy.context(_answer.text, 1500).isEmpty) {
      setState(() => _error = TutorPolicy.reminder);
      return;
    }
    _answers[LearnerMemory.keys[_step]] = _answer.text.trim();
    final reconnect = _state == VoiceState.listening || _state == VoiceState.tutorSpeaking;
    _voice.disconnect();
    if (_step < 3) {
      setState(() {
        _step++;
        _answer.text = _answers[LearnerMemory.keys[_step]] ?? '';
        _subtitle = '';
        _error = null;
      });
      if (reconnect) await _connect();
    } else {
      setState(() => _saving = true);
      try {
        await ref.read(userProfileProvider.notifier).saveIntroduction(_answers);
        if (mounted) Navigator.pop(context);
      } catch (_) {
        if (mounted) {
          setState(() {
            _saving = false;
            _error = 'No se pudo guardar. Inténtalo de nuevo.';
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _voice.dispose();
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final connected =
        _state == VoiceState.listening ||
        _state == VoiceState.tutorSpeaking ||
        _state == VoiceState.waitingReply ||
        _state == VoiceState.responseDelayed ||
        _state == VoiceState.reconnecting;
    final busy = _saving || _state == VoiceState.connecting;
    return Scaffold(
      appBar: AppBar(title: const Text('Conozcámonos')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'TU INGLÉS, A TU MANERA',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Una conversación antes de empezar',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'Cuéntale al tutor un poco de ti. Hablará en ${profile.nativeLanguage}. Puedes hablar, escribir o editar lo que se transcriba.',
                ),
                const SizedBox(height: 24),
                LinearProgressIndicator(
                  value: (_step + 1) / 4,
                  borderRadius: BorderRadius.circular(8),
                  minHeight: 8,
                ),
                const SizedBox(height: 12),
                Text('Pregunta ${_step + 1} de 4'),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.waving_hand_rounded, size: 32),
                        const SizedBox(height: 16),
                        Text(
                          LearnerMemory.questions[_step],
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.tonalIcon(
                          onPressed: busy
                              ? null
                              : connected
                              ? _voice.disconnect
                              : _connect,
                          icon: Icon(connected ? Icons.stop_rounded : Icons.mic_rounded),
                          label: Text(
                            _state == VoiceState.connecting
                                ? 'Conectando…'
                                : connected
                                ? 'Detener voz para editar'
                                : 'Hablar con el tutor',
                          ),
                        ),
                        if (connected)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              _state == VoiceState.reconnecting
                                  ? 'Recuperando la conversación…'
                                  : _state == VoiceState.tutorSpeaking
                                  ? 'El tutor está hablando…'
                                  : 'Te escucho. Responde con naturalidad.',
                            ),
                          ),
                        if (!connected && _subtitle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(_subtitle),
                          ),
                        const SizedBox(height: 20),
                        if (!connected)
                          TextField(
                            controller: _answer,
                            minLines: 3,
                            maxLines: 8,
                            maxLength: 1500,
                            readOnly: connected,
                            decoration: const InputDecoration(
                              labelText: 'Tu respuesta',
                              hintText: 'Cuéntame…',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () {
                                  _voice.disconnect();
                                  _answer.text = 'Prefiero no responder';
                                },
                          child: const Text('Prefiero no responder'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tus respuestas se guardan en este dispositivo y se comparten con el tutor al iniciar una sesión para personalizar los ejemplos. Puedes editarlas o borrarlas.',
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_step > 0)
                      TextButton(
                        onPressed: busy
                            ? null
                            : () {
                                _voice.disconnect();
                                _answers[LearnerMemory.keys[_step]] = _answer.text.trim();
                                setState(() {
                                  _step--;
                                  _answer.text = _answers[LearnerMemory.keys[_step]] ?? '';
                                  _subtitle = '';
                                  _error = null;
                                });
                              },
                        child: const Text('Anterior'),
                      ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: busy ? null : _next,
                      icon: Icon(
                        _step == 3 ? Icons.check_rounded : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _saving
                            ? 'Guardando…'
                            : _step == 3
                            ? 'Guardar mi presentación'
                            : 'Siguiente',
                      ),
                    ),
                  ],
                ),
                if (profile.learnerMemory.isNotEmpty)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () async {
                            _voice.disconnect();
                            setState(() => _saving = true);
                            try {
                              await ref
                                  .read(userProfileProvider.notifier)
                                  .saveIntroduction({});
                              if (context.mounted) Navigator.pop(context);
                            } catch (_) {
                              if (mounted) {
                                setState(() {
                                  _saving = false;
                                  _error =
                                      'No se pudo borrar tu presentación. Inténtalo de nuevo.';
                                });
                              }
                            }
                          },
                    child: const Text('Borrar mi presentación guardada'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
