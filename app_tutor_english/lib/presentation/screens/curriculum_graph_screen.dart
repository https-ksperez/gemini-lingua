import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/curriculum_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duolingo_level_path_widget.dart';
import '../widgets/duolingo_unit_modal.dart';
import 'welcome_conversation_screen.dart';
import 'settings_screen.dart';

class CurriculumGraphScreen extends ConsumerStatefulWidget {
  const CurriculumGraphScreen({super.key});
  @override
  ConsumerState<CurriculumGraphScreen> createState() =>
      _CurriculumGraphScreenState();
}

class _CurriculumGraphScreenState extends ConsumerState<CurriculumGraphScreen> {
  bool _list = false;
  @override
  Widget build(BuildContext context) {
    final nodes = ref.watch(curriculumNodesProvider);
    final profile = ref.watch(userProfileProvider);
    final activeId = ref.watch(activeNodeIdProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu ruta de inglés'),
        actions: [
          IconButton(
              tooltip: _list ? 'Ver ruta' : 'Ver lista',
              onPressed: () => setState(() => _list = !_list),
              icon: Icon(
                  _list ? Icons.alt_route_rounded : Icons.view_list_rounded)),
          IconButton(
              tooltip: 'Mi perfil',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ],
      ),
      body: SafeArea(
          child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      profile.username.isEmpty
                          ? 'Un paso más, cada día.'
                          : '¡Vamos, ${profile.username}!',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Practica en voz alta y avanza a tu ritmo.'),
                ],
              )),
        ),
        if (!profile.hasIntroduction)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Card(
                child: ListTile(
              leading: const Icon(Icons.waving_hand_outlined),
              title: const Text('Haz que tu aprendizaje sea personal'),
              subtitle: const Text('Conoce a tu tutor con cuatro preguntas.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WelcomeConversationScreen())),
            )),
          ),
        Expanded(
            child: nodes.when(
          data: (items) {
            if (items.isEmpty) {
              return const Center(
                  child: Text('Todavía no hay lecciones disponibles.'));
            }
            final available = items.where((n) => !n.isLocked && !n.isCompleted);
            final selected = items.any(
                    (n) => n.id == activeId && !n.isLocked && !n.isCompleted)
                ? activeId
                : available.firstOrNull?.id ?? activeId;
            if (_list) {
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final node = items[index];
                  return Card(
                      child: ListTile(
                    leading: Icon(node.isLocked
                        ? Icons.lock_outline
                        : node.isCompleted
                            ? Icons.check_circle
                            : Icons.play_circle_outline),
                    title: Text(node.title),
                    subtitle: Text(node.cefrLevel),
                    onTap: () => DuolingoUnitModal.show(context, node),
                  ));
                },
              );
            }
            return DuolingoLevelPathWidget(
                nodes: items,
                activeNodeId: selected,
                onSelectNode: (node) =>
                    ref.read(activeNodeIdProvider.notifier).state = node.id);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(
              child: TextButton(
            onPressed: () => ref.invalidate(curriculumNodesProvider),
            child: const Text('No se pudo cargar la ruta. Reintentar'),
          )),
        )),
      ])),
    );
  }
}
