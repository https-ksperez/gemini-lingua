import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LegacyKeyMigrationFailure implements Exception {
  const LegacyKeyMigrationFailure();
}

/// Credentials live separately from the profile, prompts, and Riverpod state.
/// Browsers have no equivalent to the phone's Keystore. Never use localStorage.
abstract final class TutorVault {
  static const _legacyKey = 'tutor_api_key';
  static const _key = 'gemini_personal_v1';
  static const _profile = 'learner_profile_v1';
  static const _platform = MethodChannel('com.gdg.app_tutor_english/security');
  static const _data = FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'lingua_profile', resetOnError: false),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device),
  );
  static const _credential = FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'lingua_key', resetOnError: false),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.passcode),
  );
  static const _authenticated = FlutterSecureStorage(
    aOptions: AndroidOptions.biometric(
      storageNamespace: 'lingua_key',
      enforceBiometrics: true,
      requireBiometricsPerOperation: true,
      resetOnError: false,
      biometricPromptTitle: 'Desbloquea la conexión del tutor',
      biometricPromptSubtitle: 'Confirma tu identidad para usar tu clave de Google AI Studio.',
    ),
  );

  static String? _browserKey;
  static String? _browserProfile;

  static Future<FlutterSecureStorage> _keyStore() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android 11+ accepts PIN, pattern or strong biometrics with CryptoObject.
      final sdk = await _platform.invokeMethod<int>('sdk');
      if (sdk == null) throw StateError('No se pudo verificar el dispositivo.');
      if (sdk >= 30) return _authenticated;
    }
    return _credential;
  }

  static bool validKey(String value) =>
      RegExp(r'^[A-Za-z0-9._-]{20,256}$').hasMatch(value) &&
      !value.contains('your_gemini_api_key_here');

  static Future<String> readKey() async {
    if (kIsWeb) return _browserKey ?? '';
    final store = await _keyStore();
    if (!await store.containsKey(key: _key)) return '';
    final value = await store.read(key: _key);
    return value != null && validKey(value) ? value : '';
  }

  static Future<void> saveKey(String input) => _writeKey(input, migrating: false);

  static Future<void> _writeKey(String input, {required bool migrating}) async {
    final value = input.trim();
    if (!validKey(value)) throw const FormatException('Clave no válida.');
    if (kIsWeb) {
      _browserKey = value;
    } else {
      final store = await _keyStore();
      await store.write(key: _key, value: value);
      // Only migration needs a second unlock to verify the copy before removal.
      if (!await store.containsKey(key: _key) ||
          (migrating && await store.read(key: _key) != value)) {
        throw StateError('No se pudo comprobar la escritura segura.');
      }
    }
    await removeLegacyCopy();
  }

  static Future<void> removeLegacyCopy() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_legacyKey) && !await prefs.remove(_legacyKey)) {
      await prefs.reload();
      throw StateError('No se pudo retirar la clave antigua.');
    }
  }

  static Future<void> migrateKey(SharedPreferences prefs) async {
    if (!prefs.containsKey(_legacyKey)) return;
    try {
      final legacy = prefs.getString(_legacyKey)?.trim() ?? '';
      // Resume interrupted migrations without overwriting a more recent key.
      if (validKey(legacy) && (await readKey()).isEmpty) {
        await _writeKey(legacy, migrating: true);
      } else {
        await removeLegacyCopy();
      }
    } catch (_) {
      throw const LegacyKeyMigrationFailure();
    }
  }

  static Future<void> deleteKey() async {
    await removeLegacyCopy();
    if (kIsWeb) {
      _browserKey = null;
      return;
    }
    final store = await _keyStore();
    await store.delete(key: _key);
    if (await store.containsKey(key: _key)) {
      throw StateError('No se pudo eliminar la clave.');
    }
  }

  static Future<String?> readProfile() async =>
      kIsWeb ? _browserProfile : _data.read(key: _profile);

  static Future<void> writeProfile(String profile) async {
    if (kIsWeb) {
      _browserProfile = profile;
    } else {
      await _data.write(key: _profile, value: profile);
    }
  }

  static Future<void> deleteProfile() async {
    if (kIsWeb) {
      _browserProfile = null;
    } else {
      await _data.delete(key: _profile);
    }
  }
}
