import 'package:flutter_test/flutter_test.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:app_tutor_english/core/utils/audio_player_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_tutor_english/core/utils/user_profile_storage.dart';
import 'package:app_tutor_english/presentation/providers/user_profile_provider.dart';
import 'package:app_tutor_english/domain/models/user_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('speech speed survives restart, other profile edits, and reset',
      () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = UserProfileNotifier();
    await notifier.ready;
    expect(notifier.state.speechSpeed, 0.85);
    notifier.setSpeechSpeed(0.75);
    await UserProfileStorage.save(notifier.state.copyWith(username: 'Ana'));
    expect((await UserProfileStorage.load()).speechSpeed, 0.75);
    expect((await UserProfileStorage.load()).username, 'Ana');
    await UserProfileStorage.clear();
    expect((await UserProfileStorage.load()).speechSpeed, 0.85);
    notifier.dispose();
  });
  test('out-of-range saved speed is clamped', () async {
    SharedPreferences.setMockInitialValues({'tutor_speech_speed': 5.0});
    expect((await UserProfileStorage.load()).speechSpeed, 1.15);
    expect(const UserProfile().copyWith(username: 'Ana').speechSpeed, 0.85);
  });
  test('leaving vocabulary cancels a preview still preparing its voice',
      () async {
    const channel = MethodChannel('flutter_tts');
    final prepared = Completer<int>();
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'setLanguage') return prepared.future;
      return 1;
    });
    final audio = AudioPlayerService();
    final pending = audio.speak('apple');
    await Future<void>.delayed(Duration.zero);
    await audio.stop();
    prepared.complete(1);
    await pending;
    expect(calls, isNot(contains('speak')));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
}
