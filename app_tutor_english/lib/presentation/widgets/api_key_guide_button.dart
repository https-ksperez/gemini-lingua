import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ApiKeyGuideButton extends StatelessWidget {
  const ApiKeyGuideButton({super.key, required this.saveLabel, required this.enabled});

  final String saveLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.help_outline),
    label: const Text('Cómo obtener mi clave'),
    onPressed: enabled
        ? () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => _ApiKeyGuide(saveLabel: saveLabel)),
            );
          }
        : null,
  );
}

class _ApiKeyGuide extends StatelessWidget {
  const _ApiKeyGuide({required this.saveLabel});

  final String saveLabel;
  static final _apiKeysPage = Uri.https('aistudio.google.com', '/api-keys');

  Future<void> _openAiStudio(BuildContext context) async {
    try {
      if (await launchUrl(_apiKeysPage, mode: LaunchMode.externalApplication)) {
        return;
      }
    } on PlatformException {
      // Leave the visible official URL available for manual navigation.
    } on MissingPluginException {
      // The browser integration is unavailable on this build.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Abre el enlace que aparece aquí en tu navegador.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tu clave de Google AI Studio')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Cada persona conecta el tutor con una clave de su cuenta de Google. '
                  'El uso de Gemini cuenta para la cuota del proyecto asociado a esa clave '
                  'y puede generar cargos si el proyecto tiene facturación activa.',
                ),
                const SizedBox(height: 24),
                const _GuideStep(
                  number: 1,
                  title: 'Inicia sesión en Google AI Studio',
                  description:
                      'Abre Google AI Studio con tu cuenta de Google. '
                      'Si te pide aceptar las condiciones de uso, revísalas antes de continuar.',
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: () => _openAiStudio(context),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Abrir Google AI Studio'),
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(_apiKeysPage.toString(), style: theme.textTheme.bodySmall),
                const SizedBox(height: 24),
                const _GuideStep(
                  number: 2,
                  title: 'Crea tu clave',
                  description:
                      'En Claves de API (API Keys), elige Crear clave de API '
                      '(Create API key). Selecciona tu proyecto o crea uno si hace falta. '
                      'Si ya tienes una clave de Gemini en el listado, puedes usarla.',
                ),
                const SizedBox(height: 20),
                const _GuideStep(
                  number: 3,
                  title: 'Copia la clave',
                  description:
                      'Usa el botón Copiar junto a la clave en Google AI Studio. '
                      'Trátala como una contraseña y mantenla fuera de chats y capturas.',
                ),
                const SizedBox(height: 20),
                _GuideStep(
                  number: 4,
                  title: 'Guárdala en Gemini Lingua',
                  description:
                      'Vuelve a esta app, cierra la guía y pega la clave en el campo '
                      '«Clave de Google AI Studio». Toca «$saveLabel» y confirma el '
                      'desbloqueo del teléfono si Android te lo pide.',
                ),
                const SizedBox(height: 20),
                const _GuideStep(
                  number: 5,
                  title: 'Prueba el tutor',
                  description:
                      'Inicia una conversación. Si acabas de crear la clave y el '
                      'tutor no conecta, espera un minuto y vuelve a intentarlo.',
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Volver al campo de la clave'),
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

class _GuideStep extends StatelessWidget {
  const _GuideStep({required this.number, required this.title, required this.description});

  final int number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$number. $title', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(description),
    ],
  );
}
