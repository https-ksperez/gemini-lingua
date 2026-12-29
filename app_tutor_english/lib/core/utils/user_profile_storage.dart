import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/models/learner_memory.dart';
import 'tutor_vault.dart';

/// A single encrypted snapshot prevents partial edits to the learner's profile.
/// SharedPreferences is used only for one-time migration and curriculum scores.
abstract final class UserProfileStorage {
  static const _fields = [
    'native_language',
    'interests',
    'selected_voice',
    'starting_level',
    'is_onboarded',
    'username',
    'has_done_app_tour',
    'speech_speed',
    'completed_welcome',
    'learner_memory',
    'conversation_topic',
  ];

  static Future<UserProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    await TutorVault.migrateKey(prefs);
    final stored = await TutorVault.readProfile();
    final legacy = {
      for (final field in _fields)
        if (prefs.containsKey('tutor_$field')) field: prefs.get('tutor_$field'),
    };
    final data = stored == null ? legacy : jsonDecode(stored) as Map<String, dynamic>;

    final profile = _decode(data);
    if (legacy.isNotEmpty) {
      if (stored == null) {
        await save(profile);
        if (await TutorVault.readProfile() != _encode(profile)) {
          throw StateError('No se pudo comprobar el perfil.');
        }
      }
      await _removeLegacy(prefs);
    }
    return profile;
  }

  static UserProfile _decode(Map<String, dynamic> data) {
    const defaults = UserProfile();
    String field(String key, String fallback) =>
        data[key] is String ? data[key] as String : fallback;
    final savedVoice = field('selected_voice', defaults.selectedVoice);
    final voice = savedVoice == 'Aria' ? 'Kore' : savedVoice;
    final level = field('starting_level', defaults.startingLevel);
    final speed = data['speech_speed'];
    return UserProfile(
      speechSpeed: speed is num && speed.isFinite
          ? speed.toDouble().clamp(0.75, 1.15)
          : defaults.speechSpeed,
      nativeLanguage: field('native_language', defaults.nativeLanguage),
      interests: data['interests'] is List
          ? (data['interests'] as List).whereType<String>().take(12).toList()
          : defaults.interests,
      selectedVoice: const ['Aoede', 'Puck', 'Fenrir', 'Charon', 'Kore'].contains(voice)
          ? voice
          : defaults.selectedVoice,
      startingLevel: const ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'].contains(level)
          ? level
          : defaults.startingLevel,
      isOnboarded: data['is_onboarded'] == true,
      hasCompletedWelcome: data['completed_welcome'] == true,
      hasDoneAppTour: data['has_done_app_tour'] == true,
      username: field('username', ''),
      learnerMemory: _readMemory(data['learner_memory']),
      conversationTopic: field('conversation_topic', defaults.conversationTopic),
    );
  }

  static Map<String, String> _readMemory(Object? value) {
    try {
      final decoded = value is String ? jsonDecode(value) : value;
      if (decoded is! Map) return {};
      return {
        for (final key in LearnerMemory.keys)
          if (decoded[key] is String && (decoded[key] as String).length <= 1500)
            key: decoded[key] as String,
      };
    } on FormatException {
      return {};
    }
  }

  static String _encode(UserProfile profile) => jsonEncode({
    'learner_memory': profile.learnerMemory,
    'conversation_topic': profile.conversationTopic,
    'speech_speed': profile.speechSpeed,
    'native_language': profile.nativeLanguage,
    'interests': profile.interests,
    'selected_voice': profile.selectedVoice,
    'starting_level': profile.startingLevel,
    'is_onboarded': profile.isOnboarded,
    'completed_welcome': profile.hasCompletedWelcome,
    'username': profile.username,
    'has_done_app_tour': profile.hasDoneAppTour,
  });

  // Start the first write immediately. Queue later snapshots so rapid edits
  // cannot restore an older name, preference or deleted introduction.
  static Future<void>? _pending;

  static Future<void> save(UserProfile profile) {
    final snapshot = _encode(profile);
    final previous = _pending;
    final write = previous == null
        ? TutorVault.writeProfile(snapshot)
        : previous.then((_) => TutorVault.writeProfile(snapshot));
    final settled = write.catchError((Object _) {});
    _pending = settled;
    settled.then((_) {
      if (identical(_pending, settled)) _pending = null;
    });
    return write;
  }

  static Future<void> _removeLegacy(SharedPreferences prefs) async {
    for (final field in _fields) {
      final key = 'tutor_$field';
      if (prefs.containsKey(key) && !await prefs.remove(key)) {
        await prefs.reload();
        throw StateError('No se pudieron retirar los datos antiguos.');
      }
    }
  }

  static Future<void> clear() async {
    await _pending;
    await TutorVault.deleteKey();
    await _removeLegacy(await SharedPreferences.getInstance());
    await TutorVault.deleteProfile();
  }
}
