import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'audio_playback/audio_playback_stub.dart'
    if (dart.library.js_interop) 'audio_playback/audio_playback_web.dart';

/// Cross-platform audio playback service for non-Live-API voice needs
/// (e.g., test speaker button, offline voice preview)
class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  factory AudioPlayerService() => _instance;
  AudioPlayerService._internal();

  int _speechGeneration = 0;
  FlutterTts? _mobileTts;
  String _currentVoice = 'Aoede';
  String get currentVoice => _currentVoice;

  void init() {
    if (!kIsWeb) {
      try {
        _mobileTts = FlutterTts();
        _mobileTts?.setLanguage('en-US');
        _mobileTts?.setPitch(1.0);
        _mobileTts?.setSpeechRate(0.85);
      } catch (_) {}
    }
  }

  void setVoice(String voiceName) {
    _currentVoice = voiceName;
  }

  Future<void> speak(String text,
      {String? voice, double speed = 0.85, void Function()? onFinished}) async {
    final generation = ++_speechGeneration;
    if (text.isEmpty) {
      onFinished?.call();
      return;
    }
    final activeVoice = voice ?? _currentVoice;

    if (kIsWeb) {
      try {
        jsSetPreviewSpeed(speed);
        jsSpeakTutorText(text, activeVoice, onFinished: onFinished);
      } catch (_) {
        debugPrint('[AudioPlayerService] Web TTS unavailable');
        onFinished?.call();
      }
    } else {
      try {
        if (_mobileTts == null) init();
        await _mobileTts?.stop();
        if (generation != _speechGeneration) return;
        _mobileTts?.setCompletionHandler(() {
          onFinished?.call();
        });
        await _mobileTts?.setLanguage('en-US');
        await _mobileTts?.setSpeechRate(0.5 * speed.clamp(0.75, 1.15));
        if (generation != _speechGeneration) return;
        await _mobileTts?.speak(text);
      } catch (_) {
        debugPrint('[AudioPlayerService] Mobile TTS unavailable');
        onFinished?.call();
      }
    }
  }

  Future<void> stop() async {
    _speechGeneration++;
    if (kIsWeb) jsStopPreview();
    if (!kIsWeb) {
      try {
        await _mobileTts?.stop();
      } catch (_) {}
    }
  }
}
