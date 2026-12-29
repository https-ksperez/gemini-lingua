import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/audio_player_service.dart';
import '../../domain/models/vocabulary_category.dart';
import '../../domain/models/tutor_session_state.dart';
import '../providers/live_tutor_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/speech_speed_control.dart';
import 'live_tutor_screen.dart';

IconData _categoryIcon(String id) => switch (id) {
      'fruits' => Icons.local_grocery_store_rounded,
      'objects' => Icons.backpack_rounded,
      'transport' => Icons.directions_bus_rounded,
      'animals' => Icons.pets_rounded,
      'colors' => Icons.palette_rounded,
      _ => Icons.location_city_rounded,
    };

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Vocabulario')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Text('Una palabra abre una conversación.',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            const Text(
                'Escucha, repite y aprende a usar cada palabra. Elige una categoría para empezar.'),
            const SizedBox(height: 24),
            for (final category in vocabularyCategories)
              Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      leading:
                          CircleAvatar(child: Icon(_categoryIcon(category.id))),
                      title: Text(category.title,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          '${category.description}\n${category.words.length} palabras · escucha y pronunciación'),
                      trailing: const Icon(Icons.arrow_forward_rounded),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => VocabularyCategoryScreen(
                                  category: category))),
                    ),
                  )),
          ]),
        ))),
      );
}

class VocabularyCategoryScreen extends ConsumerStatefulWidget {
  final VocabularyCategory category;
  const VocabularyCategoryScreen({super.key, required this.category});
  @override
  ConsumerState<VocabularyCategoryScreen> createState() =>
      _VocabularyCategoryScreenState();
}

class _VocabularyCategoryScreenState
    extends ConsumerState<VocabularyCategoryScreen> {
  final _audio = AudioPlayerService();
  bool _starting = false;
  bool _ownsPreview = false;
  bool get _conversationActive {
    final state = ref.read(liveTutorProvider);
    return state.isConnected ||
        state.voiceState == VoiceState.connecting ||
        state.voiceState == VoiceState.evaluating;
  }

  Future<void> _speak(String text) async {
    if (_conversationActive || _starting) return;
    _ownsPreview = true;
    await _audio.speak(text, speed: ref.read(userProfileProvider).speechSpeed);
  }

  Future<void> _practice() async {
    if (_starting || _conversationActive) return;
    setState(() => _starting = true);
    await _audio.stop();
    _ownsPreview = false;
    if (!mounted) return;
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => LiveTutorScreen(
                isFullScreenSession: true,
                isFreeMode: true,
                autoStart: true,
                vocabulary: widget.category)));
    if (mounted) setState(() => _starting = false);
  }

  @override
  void dispose() {
    if (_ownsPreview) _audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    ref.watch(liveTutorProvider.select((s) => s.voiceState));
    final blocked = _conversationActive || _starting;
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Align(
              alignment: Alignment.centerLeft,
              child: Icon(_categoryIcon(widget.category.id),
                  size: 48, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 12),
          Text(widget.category.description,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SpeechSpeedControl(
              value: profile.speechSpeed,
              onChanged: ref.read(userProfileProvider.notifier).setSpeechSpeed),
          const SizedBox(height: 20),
          FilledButton.icon(
              onPressed: blocked ? null : _practice,
              icon: const Icon(Icons.mic_rounded),
              label: const Text('Practicar pronunciación con el tutor')),
          const SizedBox(height: 8),
          Text(blocked
              ? 'Termina la conversación activa para escuchar o iniciar otra práctica.'
              : 'Escucha una palabra o practica con el tutor. Usa audífonos si hay ruido.'),
          const SizedBox(height: 20),
          for (final word in widget.category.words)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text(word.english,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700))),
                          IconButton.filledTonal(
                              tooltip: 'Escuchar ${word.english}',
                              onPressed:
                                  blocked ? null : () => _speak(word.english),
                              icon: const Icon(Icons.volume_up_rounded)),
                        ]),
                        Text(word.meaning,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 16),
                        Text(word.example,
                            style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 8),
                        Text(word.pronunciationTip),
                        TextButton.icon(
                            onPressed:
                                blocked ? null : () => _speak(word.example),
                            icon: const Icon(Icons.hearing_rounded),
                            label: const Text('Escuchar ejemplo')),
                      ],
                    ))),
        ]),
      ))),
    );
  }
}
