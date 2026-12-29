import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/tutor_vault.dart';

/// Always blank when opened. The saved credential is never loaded into a widget.
class CredentialField extends StatefulWidget {
  const CredentialField({super.key, required this.controller, required this.busy});
  final TextEditingController controller;
  final bool busy;

  static const privacy = kIsWeb
      ? 'La clave y tu perfil solo duran en esta pestaña. Usa un dispositivo de confianza.'
      : 'Tu clave personal se guarda cifrada. En Android 11 o posterior confirma tu identidad al guardar, iniciar una conversación y solicitar una evaluación.';

  static Future<bool> save(BuildContext context, TextEditingController controller) async {
    final value = controller.text.trim();
    if (!TutorVault.validKey(value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisa que la clave esté completa y sin espacios.')),
      );
      return false;
    }
    FocusScope.of(context).unfocus();
    controller.clear();
    try {
      await TutorVault.saveKey(value);
      return true;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo confirmar el guardado seguro. Comprueba el bloqueo de pantalla e inténtalo de nuevo.',
            ),
          ),
        );
      }
      return false;
    }
  }

  @override
  State<CredentialField> createState() => _CredentialFieldState();
}

class _CredentialFieldState extends State<CredentialField> {
  static const _channel = MethodChannel('com.gdg.app_tutor_english/security');
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  late final AppLifecycleListener _lifecycle;
  bool _protected = !_android;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: widget.controller.clear);
    if (_android) unawaited(_protect());
  }

  Future<void> _protect() async {
    try {
      await _channel.invokeMethod<void>('protectScreen', true);
      if (mounted) setState(() => _protected = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_android) {
      unawaited(_channel.invokeMethod<void>('protectScreen', false).catchError((Object _) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Text('No se pudo proteger la pantalla. Vuelve a abrir esta sección.');
    }
    return TextField(
      controller: widget.controller,
      onChanged: (_) => ScaffoldMessenger.of(context).removeCurrentSnackBar(),
      enabled: _protected && !widget.busy,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autofillHints: null,
      keyboardType: TextInputType.visiblePassword,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      maxLength: 256,
      decoration: const InputDecoration(
        labelText: 'Clave de Google AI Studio',
        counterText: '',
        prefixIcon: Icon(Icons.key_rounded),
        border: OutlineInputBorder(),
      ),
    );
  }
}
