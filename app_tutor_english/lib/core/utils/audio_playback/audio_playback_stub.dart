void jsStartMicCapture(void Function(String base64Chunk) onChunk,
    void Function(String error) onError) {}
void jsStopMicCapture() {}
void jsPlayPcmChunk(String base64Data) {}
void jsClearAudioPlayback() {}
void jsSetOnPlaybackComplete(void Function() callback) {}
void jsSpeakTutorText(String text, String? voiceChoice,
    {void Function()? onFinished}) {}
void jsSetTutorVoice(String voiceName) {}

void jsSetPreviewSpeed(double speed) {}
void jsStopPreview() {}
