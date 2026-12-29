import 'dart:collection';
import 'dart:typed_data';

/// PCM durations drive endpointing, independently of native detector frame size.
class SpeechTurnGate {
  final void Function() onStart;
  final void Function(Uint8List) onAudio;
  final void Function() onEnd;
  SpeechTurnGate(
      {required this.onStart, required this.onAudio, required this.onEnd});
  final Queue<Uint8List> _preRoll = Queue();
  bool active = false;
  int _preRollSamples = 0;
  int _speechSamples = 0;
  int _quietSamples = 0;
  static const _onsetSamples = 1536; // 96 ms of sustained speech.
  static const _endSamples =
      32000; // Two seconds of non-speech at 16 kHz, allowing thinking pauses.
  static const _preRollLimit = 4096; // 256 ms keeps the first syllable.

  void add(Uint8List pcm, {required bool speech}) {
    final samples = pcm.length ~/ 2;
    if (samples == 0) return;
    if (!active) {
      _preRoll.add(pcm);
      _preRollSamples += samples;
      while (_preRoll.length > 1 &&
          _preRollSamples - _preRoll.first.length ~/ 2 >= _preRollLimit) {
        _preRollSamples -= _preRoll.removeFirst().length ~/ 2;
      }
      _speechSamples = speech ? _speechSamples + samples : 0;
      if (_speechSamples < _onsetSamples) return;
      active = true;
      _quietSamples = 0;
      onStart();
      for (final frame in _preRoll) {
        onAudio(frame);
      }
      _preRoll.clear();
      _preRollSamples = 0;
      return;
    }
    onAudio(pcm);
    if (speech) {
      _speechSamples += samples;
      // A single false-positive noise frame must not restart the silence window.
      if (_speechSamples >= _onsetSamples) _quietSamples = 0;
    } else {
      _speechSamples = 0;
      _quietSamples += samples;
      if (_quietSamples >= _endSamples) finish();
    }
  }

  void finish() {
    final wasActive = active;
    reset();
    if (wasActive) onEnd();
  }

  void reset() {
    active = false;
    _speechSamples = 0;
    _quietSamples = 0;
    _preRollSamples = 0;
    _preRoll.clear();
  }
}
