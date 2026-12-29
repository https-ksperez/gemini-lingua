// PCM Audio Worklet Processor for Gemini Live API
// Captures mic audio, downsamples to 16kHz, converts to Int16 PCM, and posts chunks
class PcmCaptureProcessor extends AudioWorkletProcessor {
  constructor() {
    super();
    this.buffer = [];
    this.targetSampleRate = 16000;
    // sampleRate is the AudioContext's sample rate (usually 44100 or 48000)
    this.inputSampleRate = sampleRate;
    this.ratio = this.inputSampleRate / this.targetSampleRate;
    this.resampleIndex = 0;
    // Send a chunk every 20ms worth of 16kHz audio = 320 samples
    this.chunkSize = 320;
  }

  process(inputs, outputs, parameters) {
    const input = inputs[0];
    if (!input || !input[0] || input[0].length === 0) return true;

    const channelData = input[0]; // Float32Array, mono

    // Downsample by picking samples at the target rate
    for (let i = 0; i < channelData.length; i++) {
      this.resampleIndex += 1;
      if (this.resampleIndex >= this.ratio) {
        this.resampleIndex -= this.ratio;
        // Convert float32 [-1, 1] to int16 [-32768, 32767]
        const s = Math.max(-1, Math.min(1, channelData[i]));
        const int16 = s < 0 ? s * 0x8000 : s * 0x7FFF;
        this.buffer.push(int16);
      }
    }

    // When we have enough samples, send the chunk
    while (this.buffer.length >= this.chunkSize) {
      const chunk = this.buffer.splice(0, this.chunkSize);
      const int16Array = new Int16Array(chunk);
      this.port.postMessage({ pcmChunk: int16Array.buffer }, [int16Array.buffer]);
    }

    return true;
  }
}

registerProcessor('pcm-capture-processor', PcmCaptureProcessor);
