import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';

/// Only this boundary sends the long-lived credential. No URLs or response
/// bodies from this client may be displayed in an error or a log.
class GeminiGateway {
  static const host = 'generativelanguage.googleapis.com';
  static final liveEndpoint = Uri(
    scheme: 'wss',
    host: host,
    path:
        '/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContentConstrained',
  );
  final Future<String> Function() readKey;
  final http.Client? client;

  const GeminiGateway({required this.readKey, this.client});

  /// The default of 30 minutes would cut long conversations. The margin also
  /// tolerates phones whose clock is a few time zones off. A token still opens
  /// one session only, and that session must start within a minute.
  static const tokenLifetime = Duration(hours: 8);

  /// Locks every field of [setup] and leaves only `sessionResumption` to the
  /// socket. Without a mask Gemini ignores the setup sent by the socket, and
  /// with it the handle that restores a dropped conversation. Same format as
  /// the official SDK: comma-separated paths, up to two levels deep.
  static String fieldMask(Map<String, dynamic> setup) => [
    for (final MapEntry(:key, :value) in setup.entries)
      if (value is Map && value.isNotEmpty)
        for (final child in value.keys) '$key.$child'
      else
        key,
  ].join(',');

  Future<String> liveToken(Map<String, dynamic> setup, {bool Function()? isActive}) async {
    final result = await _post('/v1beta/auth_tokens', {
      'uses': 1,
      'expireTime': DateTime.now().toUtc().add(tokenLifetime).toIso8601String(),
      'bidiGenerateContentSetup': setup,
      'fieldMask': fieldMask(setup),
    }, isActive: isActive);
    final token = result['name'];
    if (token is! String || token.isEmpty || token.contains(RegExp(r'[\s\x00-\x1f]'))) {
      throw const GeminiFailure();
    }
    return token;
  }

  Future<Map<String, dynamic>> assess(Map<String, dynamic> body) =>
      _post('/v1beta/models/${AppConstants.defaultRestModel}:generateContent', body);

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool Function()? isActive,
  }) async {
    final httpClient = client ?? http.Client();
    try {
      final key = await readKey();
      if (isActive != null && !isActive()) throw const GeminiFailure();
      if (key.isEmpty) throw const GeminiFailure(0);
      final request = http.Request('POST', Uri.https(host, path))
        ..followRedirects = false
        ..headers['x-goog-api-key'] = key
        ..headers['Content-Type'] = 'application/json; charset=utf-8'
        ..bodyBytes = utf8.encode(jsonEncode(body));
      return await _send(httpClient, request).timeout(const Duration(seconds: 20));
    } on GeminiFailure {
      rethrow;
    } catch (_) {
      throw const GeminiFailure();
    } finally {
      if (client == null) httpClient.close();
    }
  }

  Future<Map<String, dynamic>> _send(http.Client client, http.Request request) async {
    final response = await client.send(request);
    if (response.statusCode != 200) {
      await response.stream.listen(null).cancel();
      throw GeminiFailure(response.statusCode);
    }
    final bytes = <int>[];
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > 256 * 1024) throw const GeminiFailure();
      bytes.addAll(chunk);
    }
    return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  }
}

class GeminiFailure implements Exception {
  final int? status;
  const GeminiFailure([this.status]);

  String get message => switch (status) {
    0 => 'Configura tu clave de Google AI Studio para hablar con el tutor.',
    400 || 401 || 403 => 'Gemini rechazó la solicitud. Revisa tu clave y el acceso al modelo.',
    429 => 'La cuota de Gemini está agotada. Revisa tu cuenta o espera para reintentar.',
    _ =>
      'No se pudo abrir la conexión segura. Comprueba la red y desbloquea la clave del tutor.',
  };
}
