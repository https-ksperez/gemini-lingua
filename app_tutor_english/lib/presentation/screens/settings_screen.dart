import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/gdg_quito_logo.dart';
import '../widgets/credential_field.dart';
import '../widgets/api_key_guide_button.dart';
import '../../core/utils/tutor_vault.dart';
import '../providers/live_tutor_provider.dart';
import 'introduction_screen.dart';
import '../widgets/speech_speed_control.dart';
import 'acknowledgements_screen.dart';
import 'welcome_conversation_screen.dart';

enum ProfileSection {
  personal(
    'Datos personales',
    'Tu nombre y lo que el tutor sabe de ti',
    Icons.person_outline_rounded,
  ),
  learning(
    'Idioma y aprendizaje',
    'Idioma de apoyo, nivel e intereses',
    Icons.school_outlined,
  ),
  voice(
    'Voz del tutor',
    'Elige con quién quieres practicar',
    Icons.record_voice_over_outlined,
  ),
  connection('Conexión del tutor', 'Configura tu acceso a Gemini', Icons.key_rounded),
  about('Gemini Lingua', 'Nuestra comunidad y propósito', Icons.code_rounded);

  final String title;
  final String subtitle;
  final IconData icon;
  const ProfileSection(this.title, this.subtitle, this.icon);
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tu perfil')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    const GdgQuitoLogo(compact: true),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.username.isEmpty ? 'Tu espacio' : profile.username,
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text('${profile.nativeLanguage} · Inglés ${profile.startingLevel}'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                for (final section in ProfileSection.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        leading: Icon(
                          section.icon,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(
                          section.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(section.subtitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SettingsDetailScreen(section: section),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsDetailScreen extends ConsumerStatefulWidget {
  final ProfileSection section;
  const SettingsDetailScreen({super.key, required this.section});
  @override
  ConsumerState<SettingsDetailScreen> createState() => _SettingsDetailScreenState();
}

class _SettingsDetailScreenState extends ConsumerState<SettingsDetailScreen> {
  late final TextEditingController _name;
  final _key = TextEditingController();
  bool _keyBusy = false;
  static const languages = [
    'Español',
    'Português',
    'Français',
    'Deutsch',
    'Italiano',
    'English',
  ];
  static const voices = ['Aoede', 'Puck', 'Fenrir', 'Charon', 'Kore'];
  static const interests = [
    'Tecnología & IA',
    'Viajes & Cultura',
    'Trabajo & Negocios',
    'Cine y música',
    'Deportes',
    'Vida cotidiana',
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _name = TextEditingController(text: profile.username);
  }

  Future<void> _updateKey({bool remove = false}) async {
    if (_keyBusy) return;
    if (remove) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Eliminar la clave del dispositivo?'),
          content: const Text(
            'Se cerrará la conexión del tutor. Tu progreso se conserva. La clave seguirá activa en Google AI Studio.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    setState(() => _keyBusy = true);
    try {
      ref.read(liveTutorProvider.notifier).cancelSession();
      if (remove) {
        _key.clear();
        await TutorVault.deleteKey();
      } else if (!await CredentialField.save(context, _key)) {
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              remove
                  ? 'Clave eliminada del dispositivo.'
                  : 'Clave guardada. Se comprobará al conectar.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo confirmar el cambio. Desbloquea el dispositivo y reintenta.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _keyBusy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final notifier = ref.read(userProfileProvider.notifier);
    final language = languages.firstWhere(
      (lang) => profile.nativeLanguage.startsWith(lang),
      orElse: () => 'English',
    );
    final List<Widget> content;
    switch (widget.section) {
      case ProfileSection.personal:
        content = [
          TextField(
            controller: _name,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Tu nombre',
              border: OutlineInputBorder(),
            ),
            onChanged: notifier.setUsername,
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.waving_hand_outlined),
              title: const Text('Conversar para conocernos'),
              subtitle: const Text('Una bienvenida por voz con tu tutor'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeConversationScreen()),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: const Text('Revisar mi presentación'),
              subtitle: const Text('Editar o borrar las respuestas guardadas'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IntroductionScreen()),
              ),
            ),
          ),
        ];
      case ProfileSection.learning:
        content = [
          DropdownButtonFormField<String>(
            initialValue: language,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Idioma de las instrucciones',
              border: OutlineInputBorder(),
            ),
            items: languages
                .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                .toList(),
            onChanged: (lang) {
              if (lang != null) notifier.setNativeLanguage(lang);
            },
          ),
          const SizedBox(height: 12),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.school_outlined),
            title: Text('Idioma que estás aprendiendo'),
            trailing: Text('Inglés'),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: profile.startingLevel,
            decoration: const InputDecoration(
              labelText: 'Nivel de conversación',
              border: OutlineInputBorder(),
            ),
            items: [
              'A1',
              'A2',
              'B1',
              'B2',
              'C1',
              'C2',
            ].map((level) => DropdownMenuItem(value: level, child: Text(level))).toList(),
            onChanged: (level) {
              if (level != null) notifier.setStartingLevel(level);
            },
          ),
          const SizedBox(height: 24),
          Text('Lo que te gusta', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: {...interests, ...profile.interests}
                .map(
                  (interest) => FilterChip(
                    label: Text(interest),
                    selected: profile.interests.contains(interest),
                    onSelected: (_) => notifier.toggleInterest(interest),
                  ),
                )
                .toList(),
          ),
        ];
      case ProfileSection.voice:
        content = [
          SpeechSpeedControl(value: profile.speechSpeed, onChanged: notifier.setSpeechSpeed),
          const SizedBox(height: 16),
          const Text(
            'Esperaré dos segundos sin detectar voz antes de responder. Puedes tocar «Ya terminé» para responder antes.',
          ),
          const SizedBox(height: 24),
          const Text(
            'El tutor usará esta voz para hablar en el idioma elegido y practicar inglés contigo.',
          ),
          const SizedBox(height: 24),
          for (final voice in voices)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.record_voice_over_rounded),
                  title: Text(voice),
                  selected: profile.selectedVoice == voice,
                  trailing: profile.selectedVoice == voice
                      ? const Icon(Icons.check_circle_rounded)
                      : const Icon(Icons.circle_outlined),
                  onTap: () => notifier.setVoice(voice),
                ),
              ),
            ),
        ];
      case ProfileSection.connection:
        content = [
          const Text(CredentialField.privacy),
          const SizedBox(height: 12),
          const Text(
            'El campo siempre aparece vacío. En Android, la clave guardada se conserva al cerrar la app. Pega una clave nueva para añadirla o reemplazar la anterior.',
          ),
          const SizedBox(height: 12),
          ApiKeyGuideButton(saveLabel: 'Guardar conexión', enabled: !_keyBusy),
          const SizedBox(height: 24),
          CredentialField(controller: _key, busy: _keyBusy),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _keyBusy ? null : () => _updateKey(),
            child: const Text('Guardar conexión'),
          ),
          TextButton.icon(
            onPressed: _keyBusy ? null : () => _updateKey(remove: true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar clave del dispositivo'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Al conversar, el audio y los datos de aprendizaje se envían a Google Gemini. La evaluación usa las respuestas transcritas de la lección.',
          ),
        ];
      case ProfileSection.about:
        content = [
          const SizedBox(height: 16),
          const GdgQuitoLogo(),
          const SizedBox(height: 28),
          Text(
            'Kevin Perez',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 32),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Que la tecnología y la educación estén al alcance de todos',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Aprendemos, compartimos y crecemos en comunidad.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AcknowledgementsScreen()),
            ),
            icon: const Icon(Icons.favorite_outline_rounded),
            label: const Text('Agradecimientos'),
          ),
        ];
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.section.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(padding: const EdgeInsets.all(24), children: content),
          ),
        ),
      ),
    );
  }
}
