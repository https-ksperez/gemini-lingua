import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/gdg_colors.dart';
import '../../core/utils/audio_player_service.dart'; // Voice preview in selection step only
import '../providers/user_profile_provider.dart';
import '../widgets/google_pill_button.dart';
import '../widgets/credential_field.dart';
import '../widgets/api_key_guide_button.dart';

/// 4-step Google Material 3 Onboarding Wizard
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final _apiKeyController = TextEditingController();
  bool _savingKey = false;
  late TextEditingController _usernameController;

  final List<String> _languages = [
    'Español 🇪🇸',
    'Português 🇧🇷',
    'Français 🇫🇷',
    'Deutsch 🇩🇪',
    'Italiano 🇮🇹',
    'Otro / English 🌐',
  ];

  final List<Map<String, String>> _interestOptions = [
    {'title': 'Tecnología & IA', 'icon': '💻'},
    {'title': 'Viajes & Nuevas Culturas', 'icon': '✈️'},
    {'title': 'Trabajo & Negocios', 'icon': '💼'},
    {'title': 'Cine, Series & Música', 'icon': '🎬'},
    {'title': 'Vida Diaria & Amistades', 'icon': '☕'},
    {'title': 'Comida & Gastronomía', 'icon': '🍔'},
    {'title': 'Deportes & Salud', 'icon': '⚽'},
    {'title': 'Videojuegos & Entretenimiento', 'icon': '🎮'},
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _usernameController = TextEditingController(text: profile.username);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _apiKeyController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _nextPage() async {
    if (_savingKey) return;
    FocusScope.of(context).unfocus();
    if (_currentPage == 3 && _apiKeyController.text.trim().isNotEmpty) {
      setState(() => _savingKey = true);
      final saved = await CredentialField.save(context, _apiKeyController);
      if (!mounted) return;
      setState(() => _savingKey = false);
      if (!saved) return;
    }
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      // Complete onboarding
      if (_usernameController.text.trim().isNotEmpty) {
        ref.read(userProfileProvider.notifier).setUsername(_usernameController.text.trim());
      }
      ref.read(userProfileProvider.notifier).completeOnboarding();
      // NOTE: No browser TTS here — the Live API tutor will greet the user on first session.
    }
  }

  void _prevPage() {
    if (_savingKey) return;
    _apiKeyController.clear();
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Step Indicator & Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(5, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? GDGColors.googleBlue
                              : (isDark
                                    ? GDGColors.surfaceSubtleDark
                                    : GDGColors.surfaceBorderLight),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  if (_currentPage > 0)
                    TextButton(onPressed: _prevPage, child: const Text('Atrás')),
                ],
              ),
            ),

            // Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildUsernameStep(isDark),
                  _buildLanguageStep(profile, isDark),
                  _buildInterestsStep(profile, isDark),
                  _buildApiKeyStep(),
                  _buildVoiceSelectionStep(profile, isDark),
                ],
              ),
            ),

            // Bottom Navigation CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: GooglePillButton(
                label: _currentPage == 4 ? 'Conocer a mi tutor' : 'Continuar',
                icon: _currentPage == 4
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
                variant: PillButtonVariant.primary,
                isLoading: _savingKey,
                onPressed: _nextPage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsernameStep(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4285F4), Color(0xFF34A853)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.waving_hand_rounded, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 24),
          const Text(
            '¡Hola! ¿Cómo te llamas?',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const Text(
            'Puedes usar un apodo. El tutor lo recibirá para personalizar tus conversaciones en inglés.',
            style: TextStyle(fontSize: 14, color: GDGColors.textSecondaryLight, height: 1.5),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _usernameController,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Tu nombre (ej. María, Carlos...)',
              prefixIcon: const Icon(Icons.person_rounded, color: GDGColors.googleBlue),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: GDGColors.googleBlue, width: 2),
              ),
              filled: true,
              fillColor: isDark ? GDGColors.surfaceCardDark : Colors.white,
            ),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            onChanged: (val) {
              ref.read(userProfileProvider.notifier).setUsername(val);
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Puedes cambiarlo después en Configuración ⚙️',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? GDGColors.textTertiaryLight : GDGColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageStep(dynamic profile, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            '¿Cuál es tu idioma nativo?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'El tutor adaptará las explicaciones pedagógicas y las correcciones de recasting a tu lengua materna.',
            style: TextStyle(fontSize: 14, color: GDGColors.textSecondaryLight),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: _languages.length,
              itemBuilder: (context, index) {
                final lang = _languages[index];
                final isSelected = lang.startsWith('Otro')
                    ? profile.nativeLanguage == 'English'
                    : profile.nativeLanguage.contains(lang.split(' ').first);

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? GDGColors.googleBlue.withValues(alpha: 0.1)
                        : (isDark ? GDGColors.surfaceCardDark : Colors.white),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? GDGColors.googleBlue : GDGColors.surfaceBorderLight,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: ListTile(
                      title: Text(
                        lang,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? GDGColors.googleBlue : null,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: GDGColors.googleBlue)
                          : null,
                      onTap: () {
                        ref
                            .read(userProfileProvider.notifier)
                            .setNativeLanguage(
                              lang.startsWith('Otro') ? 'English' : lang.split(' ').first,
                            );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestsStep(dynamic profile, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            '¿De qué te gustaría hablar?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Personalizaremos los diálogos y escenarios conversacionales según lo que más te apasiona.',
            style: TextStyle(fontSize: 14, color: GDGColors.textSecondaryLight),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _interestOptions.map((opt) {
                  final title = opt['title']!;
                  final icon = opt['icon']!;
                  final isSelected = profile.interests.contains(title);

                  return InkWell(
                    onTap: () {
                      ref.read(userProfileProvider.notifier).toggleInterest(title);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? GDGColors.googleBlue.withValues(alpha: 0.12)
                            : (isDark ? GDGColors.surfaceCardDark : Colors.white),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? GDGColors.googleBlue
                              : GDGColors.surfaceBorderLight,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(icon, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? GDGColors.googleBlue : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeyStep() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        const SizedBox(height: 10),
        const Text(
          'Conecta tu tutor',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        const Text(CredentialField.privacy),
        const SizedBox(height: 12),
        ApiKeyGuideButton(saveLabel: 'Continuar', enabled: !_savingKey),
        const SizedBox(height: 20),
        CredentialField(controller: _apiKeyController, busy: _savingKey),
        const SizedBox(height: 16),
        const Text(
          'Puedes dejar el campo vacío y añadir tu clave en Tu perfil → Conexión del tutor.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Al hablar, Google Gemini recibe tu audio y el contexto de aprendizaje. Al evaluar una lección se envían tus respuestas transcritas. Usa un apodo y evita compartir datos privados.',
        ),
      ],
    );
  }

  Widget _buildVoiceSelectionStep(dynamic profile, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Elige la Voz de tu Tutor',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Elige la voz de Gemini. El altavoz usa la voz de tu dispositivo para leer un ejemplo.',
            style: TextStyle(fontSize: 14, color: GDGColors.textSecondaryLight),
          ),
          const SizedBox(height: 24),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Voice Option 1: Aoede (Female Warm)
                  _buildVoiceCard(
                    title: 'Aoede',
                    description: 'Voz cálida y expresiva.',
                    icon: Icons.face_3_rounded,
                    voiceName: 'Aoede',
                    isSelected: profile.selectedVoice == 'Aoede',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),

                  // Voice Option 2: Kore
                  _buildVoiceCard(
                    title: 'Kore',
                    description: 'Voz clara y firme.',
                    icon: Icons.record_voice_over_rounded,
                    voiceName: 'Kore',
                    isSelected: profile.selectedVoice == 'Kore',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),

                  // Voice Option 3: Puck (Male Dynamic)
                  _buildVoiceCard(
                    title: 'Puck',
                    description: 'Voz amigable y dinámica.',
                    icon: Icons.face_rounded,
                    voiceName: 'Puck',
                    isSelected: profile.selectedVoice == 'Puck',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),

                  // Voice Option 4: Fenrir (Male Deep)
                  _buildVoiceCard(
                    title: 'Fenrir',
                    description: 'Voz enérgica y segura.',
                    icon: Icons.record_voice_over_outlined,
                    voiceName: 'Fenrir',
                    isSelected: profile.selectedVoice == 'Fenrir',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          // Starting Level Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: GDGColors.googleBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: GDGColors.googleBlue.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.school_rounded, color: GDGColors.googleBlue, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comenzaremos con el Nivel Esencial (A1)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: GDGColors.googleBlue,
                        ),
                      ),
                      Text(
                        'Pronombres, estructura base y primeras frases reales.',
                        style: TextStyle(fontSize: 12, color: GDGColors.textSecondaryLight),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildVoiceCard({
    required String title,
    required String description,
    required IconData icon,
    required String voiceName,
    required bool isSelected,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? GDGColors.googleBlue.withValues(alpha: 0.1)
            : (isDark ? GDGColors.surfaceCardDark : Colors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? GDGColors.googleBlue : GDGColors.surfaceBorderLight,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: GDGColors.googleBlue.withValues(alpha: 0.15),
            child: Icon(icon, color: GDGColors.googleBlue),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isSelected ? GDGColors.googleBlue : null,
            ),
          ),
          subtitle: Text(description, style: const TextStyle(fontSize: 12)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.volume_up_rounded, color: GDGColors.googleBlue),
                tooltip: 'Escuchar ejemplo con la voz del dispositivo',
                onPressed: () {
                  AudioPlayerService().speak(
                    "Hello! I am $title, your English voice tutor. Let's practice speaking together!",
                    voice: voiceName,
                  );
                },
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: GDGColors.googleBlue),
            ],
          ),
          onTap: () {
            ref.read(userProfileProvider.notifier).setVoice(voiceName);
          },
        ),
      ),
    );
  }
}
