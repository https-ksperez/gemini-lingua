import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/gemini_live_audio_service.dart';
import '../../domain/models/tutor_session_state.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/gdg_quito_logo.dart';
import '../widgets/reactive_audio_waveform.dart';
import 'settings_screen.dart';
import '../widgets/speech_speed_control.dart';

class WelcomeConversationScreen extends ConsumerStatefulWidget {
  final bool onboarding;
  const WelcomeConversationScreen({super.key, this.onboarding = false});
  @override
  ConsumerState<WelcomeConversationScreen> createState() =>
      _WelcomeConversationScreenState();
}

class _WelcomeConversationScreenState
    extends ConsumerState<WelcomeConversationScreen> {
  late final GeminiLiveAudioService _voice;
  final _amplitude = ValueNotifier<double>(0);
  VoiceState _state = VoiceState.disconnected;
  String? _error;
  bool _muted = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _voice = GeminiLiveAudioService(
      onStateChanged: (state) {
        if (mounted) setState(() => _state = state);
      },
      onAmplitudeChanged: (value) {
        if (mounted) _amplitude.value = value;
      },
      onTranscriptReceived: (_) {},
      onRecastReceived: (_) {},
      onError: (error) {
        if (mounted) setState(() => _error = error);
      },
      onLearnerMemory: (answers) =>
          ref.read(userProfileProvider.notifier).saveIntroduction(answers),
      onWelcomeCompleted: _enterApp,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _connect();
    });
  }

  Future<void> _connect() async {
    final profile = ref.read(userProfileProvider);
    setState(() {
      _error = null;
      _muted = false;
    });
    _voice.setVoice(profile.selectedVoice);
    _voice.setSpeechSpeed(profile.speechSpeed);
    _voice.setUserInfo(
        username: profile.username,
        nativeLanguage: profile.nativeLanguage,
        interests: profile.interests.join(', '),
        memory: profile.learnerMemory);
    await _voice.connectWelcome();
  }

  Future<void> _enterApp() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    _voice.disconnect();
    try {
      await ref.read(userProfileProvider.notifier).completeWelcome();
      if (mounted && !widget.onboarding) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _leaving = false;
          _error = 'No se pudo guardar. Inténtalo otra vez.';
        });
      }
    }
  }

  @override
  void dispose() {
    _voice.dispose();
    _amplitude.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final connected = _state == VoiceState.listening ||
        _state == VoiceState.waitingReply ||
        _state == VoiceState.responseDelayed ||
        _state == VoiceState.reconnecting ||
        _state == VoiceState.tutorSpeaking;
    final connecting = _state == VoiceState.connecting;
    return Scaffold(
      appBar: AppBar(
          title: const Text('Conoce a tu tutor'),
          automaticallyImplyLeading: !widget.onboarding),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(children: [
          Expanded(
              child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    const GdgQuitoLogo(compact: true),
                    const SizedBox(height: 20),
                    Text('Antes de empezar, conversemos.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    Text(
                        'Una charla breve en ${profile.nativeLanguage} para conocerte y adaptar las próximas lecciones a ti.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    SpeechSpeedControl(
                        value: profile.speechSpeed,
                        onChanged: (speed) {
                          ref
                              .read(userProfileProvider.notifier)
                              .setSpeechSpeed(speed);
                          _voice.setSpeechSpeed(speed);
                        }),
                    ValueListenableBuilder<double>(
                        valueListenable: _amplitude,
                        builder: (_, value, __) => ReactiveAudioWaveform(
                            amplitude: value, voiceState: _state)),
                    Text(
                        connecting
                            ? 'Preparando el micrófono y la voz…'
                            : _state == VoiceState.reconnecting
                            ? 'Se cortó la conexión. Recuperando la conversación…'
                            : _state == VoiceState.responseDelayed
                                ? 'La respuesta está tardando. Puedes esperar o pedir que continúe.'
                                : _state == VoiceState.waitingReply
                                    ? 'Tu tutor está preparando la respuesta…'
                                    : _state == VoiceState.tutorSpeaking
                                        ? 'Tu tutor está hablando…'
                                        : connected
                                            ? (_muted
                                                ? 'Micrófono silenciado'
                                                : 'Te escucho. Cuéntame sobre ti.')
                                            : 'Vamos a conocernos',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 20),
                    const Text(
                        'Tus respuestas se guardarán en tu perfil para personalizar los ejemplos. Podrás revisarlas, cambiarlas o borrarlas.',
                        textAlign: TextAlign.center),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(_error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                      TextButton(
                          onPressed: () async {
                            _voice.disconnect();
                            await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const SettingsDetailScreen(
                                        section: ProfileSection.connection)));
                            if (mounted) _connect();
                          },
                          child: const Text('Configurar conexión')),
                      FilledButton.tonal(
                          onPressed: _connect,
                          child: const Text('Reintentar bienvenida')),
                    ],
                  ]))),
          Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(children: [
                if (_state == VoiceState.responseDelayed)
                  TextButton.icon(
                      onPressed: _voice.continueResponse,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text("Continuar respuesta")),
                if (_state == VoiceState.listening && !_muted)
                  TextButton.icon(
                      onPressed: _voice.finishUserTurn,
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Ya terminé')),
                if (connected)
                  IconButton.filledTonal(
                      tooltip:
                          _muted ? 'Activar micrófono' : 'Silenciar micrófono',
                      icon: Icon(
                          _muted ? Icons.mic_off_rounded : Icons.mic_rounded),
                      onPressed: () {
                        setState(() => _muted = !_muted);
                        _voice.setMuted(_muted);
                      }),
                TextButton(
                    onPressed: _leaving ? null : _enterApp,
                    child: Text(_leaving
                        ? 'Guardando…'
                        : widget.onboarding
                            ? 'Continuar a la app'
                            : 'Volver a mi perfil')),
              ])),
        ]),
      ))),
    );
  }
}
