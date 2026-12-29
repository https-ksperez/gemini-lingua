import 'dart:js_interop' as js;

// ---- Mic Capture ----

@js.JS('startMicCapture')
external js.JSPromise _jsStartMicCapture();

@js.JS('stopMicCapture')
external void _jsStopMicCapture();

// ---- PCM Playback ----

@js.JS('playPcmChunk')
external void _jsPlayPcmChunk(js.JSString base64Data);

@js.JS('clearAudioPlayback')
external void _jsClearAudioPlayback();

// ---- Callbacks ----

@js.JS('window.onMicPcmChunk')
external set _jsOnMicPcmChunk(js.JSFunction? fn);

@js.JS('window.onMicError')
external set _jsOnMicError(js.JSFunction? fn);

@js.JS('window.onPlaybackComplete')
external set _jsOnPlaybackComplete(js.JSFunction? fn);

@js.JS('window.onTutorFinishedSpeaking')
external set _jsOnTutorFinishedSpeaking(js.JSFunction? fn);

@js.JS('speakTutorText')
external void _jsSpeakTutorText(js.JSString text, js.JSString? voice);

@js.JS('setTutorVoice')
external void _jsSetTutorVoice(js.JSString voice);

// ---- Dart-facing API ----

void jsStartMicCapture(void Function(String base64Chunk) onChunk,
    void Function(String error) onError) {
  _jsOnMicPcmChunk = ((js.JSString chunk) {
    onChunk(chunk.toDart);
  }).toJS;
  _jsOnMicError = ((js.JSString err) {
    onError(err.toDart);
  }).toJS;
  _jsStartMicCapture();
}

void jsStopMicCapture() {
  _jsStopMicCapture();
}

void jsPlayPcmChunk(String base64Data) {
  _jsPlayPcmChunk(base64Data.toJS);
}

void jsClearAudioPlayback() {
  _jsClearAudioPlayback();
}

void jsSetOnPlaybackComplete(void Function() callback) {
  _jsOnPlaybackComplete = (() {
    callback();
  }).toJS;
}

void jsSpeakTutorText(String text, String? voiceChoice,
    {void Function()? onFinished}) {
  if (onFinished != null) {
    _jsOnTutorFinishedSpeaking = (() {
      onFinished();
    }).toJS;
  }
  _jsSpeakTutorText(text.toJS, voiceChoice?.toJS);
}

void jsSetTutorVoice(String voiceName) {
  _jsSetTutorVoice(voiceName.toJS);
}

@js.JS('setPreviewSpeed')
external void _setPreviewSpeed(js.JSNumber speed);
void jsSetPreviewSpeed(double speed) => _setPreviewSpeed(speed.toJS);
@js.JS('stopPreview')
external void jsStopPreview();
