import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_profile_provider.dart';
import '../screens/welcome_conversation_screen.dart';

class ConversationPreparation extends ConsumerWidget {
  const ConversationPreparation({super.key});
  static const topics = [
    'Conversación abierta',
    'Mi día a día',
    'Viajes',
    'Trabajo y entrevistas',
    'Tecnología',
    'Cine y música',
    'Comida',
    'Deportes',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('¿De qué hablamos hoy?',
          style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text(
          'Elige un tema para practicar inglés. El tutor te ayudará a expresarte con respeto y te guiará de vuelta al ejercicio si te desvías. Evita compartir datos privados.'),
      const SizedBox(height: 20),
      Wrap(
          spacing: 8,
          runSpacing: 8,
          children: topics
              .map((topic) => ChoiceChip(
                    label: Text(topic),
                    selected: profile.conversationTopic == topic,
                    onSelected: (_) => ref
                        .read(userProfileProvider.notifier)
                        .setConversationTopic(topic),
                  ))
              .toList()),
      const SizedBox(height: 16),
      TextFormField(
        initialValue: topics.contains(profile.conversationTopic)
            ? ''
            : profile.conversationTopic,
        maxLength: 120,
        decoration: const InputDecoration(
          labelText: 'O propone tu propio tema',
          hintText: 'Por ejemplo: preparar mi próximo viaje',
          prefixIcon: Icon(Icons.edit_note_rounded),
          border: OutlineInputBorder(),
        ),
        onChanged: (value) =>
            ref.read(userProfileProvider.notifier).setConversationTopic(
                  value.trim().isEmpty ? 'Conversación abierta' : value,
                ),
      ),
      const SizedBox(height: 16),
      Card(
          child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(profile.hasIntroduction
            ? Icons.check_circle_rounded
            : Icons.waving_hand_rounded),
        title: Text(profile.hasIntroduction
            ? 'El tutor ya sabe un poco de ti'
            : 'Primero, conozcámonos'),
        subtitle: Text(profile.hasIntroduction
            ? 'Revisa o edita tus cuatro respuestas.'
            : 'Cuatro preguntas para personalizar tu práctica.'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const WelcomeConversationScreen())),
      )),
      const SizedBox(height: 16),
      Text('Instrucciones: ${profile.nativeLanguage} · Práctica: inglés',
          style: Theme.of(context).textTheme.labelLarge),
    ]);
  }
}
