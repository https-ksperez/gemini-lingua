import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_tutor_english/data/services/speech_turn_gate.dart';

void main() {
  late SpeechTurnGate gate;
  late List<String> events;
  late List<Uint8List> audio;
  setUp(() {
    events = [];
    audio = [];
    gate = SpeechTurnGate(
        onStart: () => events.add('start'),
        onAudio: audio.add,
        onEnd: () => events.add('end'));
  });
  void frames(int count, bool speech) {
    for (var i = 0; i < count; i++) {
      gate.add(Uint8List(1024), speech: speech);
    }
  }

  test('noise alone and isolated clicks never open a turn', () {
    frames(100, false);
    for (var i = 0; i < 10; i++) {
      frames(1, true);
      frames(5, false);
    }
    expect(events, isEmpty);
    expect(audio, isEmpty);
  });
  test('onset preserves pre-roll and waits two seconds after speech', () {
    frames(10, false);
    frames(3, true);
    expect(events, ['start']);
    expect(audio.length, 8);
    frames(62, false);
    expect(gate.active, true);
    frames(3, true);
    frames(62, false);
    expect(gate.active, true);
    frames(1, false);
    expect(events, ['start', 'end']);
    final count = audio.length;
    frames(100, false);
    expect(audio.length, count);
  });
  test('mute closes once and reset discards old audio', () {
    frames(3, true);
    gate.finish();
    gate.finish();
    expect(events, ['start', 'end']);
    frames(2, true);
    gate.reset();
    frames(1, true);
    expect(events.length, 2);
    frames(2, true);
    expect(events, ['start', 'end', 'start']);
  });
  test('isolated noise bursts cannot keep an active turn open', () {
    frames(3, true);
    frames(32, false);
    frames(1, true);
    frames(31, false);
    expect(events, ['start', 'end']);
  });
}
