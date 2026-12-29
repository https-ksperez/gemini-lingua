import 'dart:async';
import 'package:flutter/material.dart';
import 'learning_loading_screen.dart';
import 'welcome_conversation_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/gdg_colors.dart';
import '../../core/utils/tutor_vault.dart';
import '../providers/navigation_provider.dart';
import '../providers/live_tutor_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/onboarding_tour_overlay.dart';
import 'curriculum_graph_screen.dart';
import 'live_tutor_screen.dart';
import 'onboarding_screen.dart';
import 'review_screen.dart';
import 'vocabulary_screen.dart';

/// Root navigation shell: Curriculum (Duolingo Path) is the PRIMARY screen!
class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  bool _opening = true;
  late final Timer _openingTimer;
  @override
  void initState() {
    super.initState();
    _openingTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _opening = false);
    });
  }

  @override
  void dispose() {
    _openingTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(userProfileReadyProvider);
    final profile = ref.watch(userProfileProvider);
    if (ready.isLoading || _opening) {
      return LearningLoadingScreen(
        title: 'Preparando tu espacio de aprendizaje…',
        nativeLanguage: ready.isLoading ? null : profile.nativeLanguage,
      );
    }
    if (ready.error is LegacyKeyMigrationFailure) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'No se pudo proteger tu clave antigua. La copia sin cifrar sigue en el dispositivo. Activa el bloqueo de pantalla y confirma la migración. Puede pedirte desbloquear dos veces para comprobar la copia.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(userProfileProvider),
                    child: const Text('Reintentar migración'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('¿Eliminar la copia sin cifrar?'),
                          content: const Text(
                            'Si aún no se pudo guardar la clave segura, deberás volver a ingresarla. Conservaremos tu perfil y progreso.',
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
                      if (confirmed != true || !mounted) return;
                      try {
                        await TutorVault.removeLegacyCopy();
                        if (mounted) ref.invalidate(userProfileProvider);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se pudo confirmar el borrado. Reintenta.'),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Eliminar la copia sin cifrar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (ready.hasError) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => ref.invalidate(userProfileProvider),
            child: const Text(
              'Desbloquea el teléfono para abrir tu perfil seguro. Reintentar',
            ),
          ),
        ),
      );
    }
    final selectedIndex = ref.watch(navigationIndexProvider);

    // Show 4-step (now 5-step) onboarding wizard on first launch
    if (!profile.isOnboarded) {
      return const OnboardingScreen();
    }

    if (!profile.hasCompletedWelcome) {
      return const WelcomeConversationScreen(onboarding: true);
    }

    // Screens: Tab 0 = Curriculum, Tab 1 = Free Conversation, Tab 2 = Progress
    final screens = [
      const CurriculumGraphScreen(),
      const LiveTutorScreen(isFreeMode: true), // Free speaking — no curriculum node
      const ReviewScreen(),
      const VocabularyScreen(),
    ];

    Widget mainContent = Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          for (var i = 0; i < screens.length; i++)
            TickerMode(enabled: i == selectedIndex, child: screens[i]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        indicatorColor: GDGColors.googleBlue.withValues(alpha: 0.15),
        onDestinationSelected: (int index) {
          if (selectedIndex == 1 && index != 1) {
            ref.read(liveTutorProvider.notifier).cancelSession();
          }
          ref.read(navigationIndexProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.alt_route_outlined),
            selectedIcon: Icon(Icons.alt_route_rounded, color: GDGColors.googleBlue),
            label: 'Mi ruta',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded, color: GDGColors.googleBlue),
            label: 'Conversar',
          ),
          NavigationDestination(
            icon: Icon(Icons.assessment_outlined),
            selectedIcon: Icon(Icons.assessment_rounded, color: GDGColors.googleBlue),
            label: 'Progreso',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded, color: GDGColors.googleBlue),
            label: 'Palabras',
          ),
        ],
      ),
    );

    // Show first-use guided tour once after onboarding is completed
    if (profile.isOnboarded && !profile.hasDoneAppTour) {
      return Stack(children: [mainContent, const OnboardingTourOverlay()]);
    }

    return mainContent;
  }
}
