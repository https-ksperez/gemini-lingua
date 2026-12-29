package com.gdg.app_tutor_english

import com.konovalov.vad.silero.VadSilero
import com.konovalov.vad.silero.config.FrameSize
import com.konovalov.vad.silero.config.Mode
import com.konovalov.vad.silero.config.SampleRate
import android.Manifest
import android.content.pm.PackageManager
import android.media.*
import android.media.audiofx.AcousticEchoCanceler
import android.media.audiofx.NoiseSuppressor
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger

class MainActivity : FlutterActivity() {
    private val main = Handler(Looper.getMainLooper())
    private val captureExecutor = Executors.newSingleThreadExecutor()
    private val playbackExecutor = Executors.newSingleThreadExecutor()
    private val playbackGeneration = AtomicInteger(0)
    private val captureGeneration = AtomicInteger(0)
    private val trackLock = Any()
    private var track: AudioTrack? = null
    private var record: AudioRecord? = null
    private var sink: EventChannel.EventSink? = null
    private var micSession: Any? = null
    private var permissionResult: MethodChannel.Result? = null
    private var echoCanceler: AcousticEchoCanceler? = null
    private var noiseSuppressor: NoiseSuppressor? = null
    private var writtenFrames = 0L
    @Volatile private var destroyed = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.gdg.app_tutor_english/security")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sdk" -> result.success(android.os.Build.VERSION.SDK_INT)
                    "protectScreen" -> {
                        if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "com.gdg.app_tutor_english/mic")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    micSession = arguments
                    sink = events
                    startRecording()
                }
                override fun onCancel(arguments: Any?) {
                    if (micSession != arguments) return
                    micSession = null
                    sink = null
                    stopRecording()
                }
            })
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.gdg.app_tutor_english/audio")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "checkPermission" -> result.success(hasPermission())
                        "requestPermission" -> {
                            if (hasPermission()) result.success(true)
                            else if (permissionResult != null) result.error("BUSY", "Permission request pending", null)
                            else {
                                permissionResult = result
                                ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), 2001)
                            }
                        }
                        "initAudio" -> { initTrack(); result.success(true) }
                        "playPcm" -> {
                            val bytes = call.argument<ByteArray>("bytes")
                            if (bytes == null || bytes.size % 2 != 0) result.error("PCM", "Invalid PCM", null)
                            else { writePcm(bytes); result.success(true) }
                        }
                        "setSpeechSpeed" -> {
                            val speed = (call.argument<Number>("speed")?.toFloat() ?: 1f).coerceIn(0.75f, 1.15f)
                            synchronized(trackLock) {
                                track?.playbackParams = PlaybackParams().setSpeed(speed).setPitch(1f)
                            }
                            result.success(true)
                        }
                        "finishPlayback" -> finishPlayback(result)
                        "stopAudio" -> { stopPlayback(); result.success(true) }
                        "startMic" -> { startRecording(); result.success(true) }
                        "stopMic" -> { stopRecording(); result.success(true) }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("AUDIO", "Audio operation failed", null)
                }
            }
    }

    private fun hasPermission() = ContextCompat.checkSelfPermission(
        this, Manifest.permission.RECORD_AUDIO
    ) == PackageManager.PERMISSION_GRANTED

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == 2001) {
            permissionResult?.success(hasPermission())
            permissionResult = null
        }
    }

    private fun initTrack() = synchronized(trackLock) {
        // A new session starts with a fresh playback head and queue.
        playbackGeneration.incrementAndGet()
        track?.pause()
        track?.flush()
        track?.release()
        track = null
        val minimum = AudioTrack.getMinBufferSize(24000, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT)
        check(minimum > 0) { "24 kHz PCM output unavailable" }
        // Keep the hardware buffer small; do not change the user's system volume.
        track = AudioTrack.Builder()
            .setAudioAttributes(AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
            .setAudioFormat(AudioFormat.Builder().setSampleRate(24000)
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
            .setBufferSizeInBytes(maxOf(minimum, 4800))
            .setTransferMode(AudioTrack.MODE_STREAM).build()
        check(track?.state == AudioTrack.STATE_INITIALIZED) { "AudioTrack initialization failed" }
        writtenFrames = 0
        track?.play()
    }

    private fun writePcm(bytes: ByteArray) {
        val generation = playbackGeneration.get()
        playbackExecutor.execute {
            Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO)
            var offset = 0
            while (!destroyed && generation == playbackGeneration.get() && offset < bytes.size) {
                val count = synchronized(trackLock) {
                    if (generation != playbackGeneration.get()) return@execute
                    val current = track ?: return@execute
                    if (current.playState != AudioTrack.PLAYSTATE_PLAYING) current.play()
                    // Nonblocking writes allow cancellation immediately, even with queued speech.
                    current.write(bytes, offset, bytes.size - offset, AudioTrack.WRITE_NON_BLOCKING)
                        .also { if (it > 0) writtenFrames += it / 2 }
                }
                if (count < 0) {
                    main.post { sink?.error("PLAYBACK", "PCM output failed", null) }
                    return@execute
                }
                offset += count
                if (count == 0) Thread.sleep(5)
            }
        }
    }

    private fun finishPlayback(result: MethodChannel.Result) {
        val generation = playbackGeneration.get()
        playbackExecutor.execute {
            // Runs after all writes for this turn. Server turnComplete is NOT playback completion.
            var checks = 0
            while (!destroyed && generation == playbackGeneration.get()) {
                val drained = synchronized(trackLock) {
                    val current = track
                    current == null || (current.playbackHeadPosition.toLong() and 0xffffffffL) >= writtenFrames
                }
                if (drained) break
                if (++checks > 1000) {
                    main.post { result.error("DRAIN_TIMEOUT", "Audio playback stalled", null) }
                    return@execute
                }
                Thread.sleep(10)
            }
            main.post { result.success(true) }
        }
    }

    private fun stopPlayback() = synchronized(trackLock) {
        playbackGeneration.incrementAndGet()
        track?.pause()
        track?.flush()
        writtenFrames = 0
    }

    private fun startRecording() {
        if (record != null || destroyed) return
        if (!hasPermission()) {
            sink?.error("PERMISSION", "Microphone permission required", null)
            return
        }
        try {
            val minimum = AudioRecord.getMinBufferSize(16000, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
            check(minimum > 0)
            val current = AudioRecord(MediaRecorder.AudioSource.VOICE_COMMUNICATION, 16000,
                AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, maxOf(minimum * 2, 3200))
            check(current.state == AudioRecord.STATE_INITIALIZED)
            record = current
            if (AcousticEchoCanceler.isAvailable()) {
                echoCanceler = AcousticEchoCanceler.create(current.audioSessionId)?.also { it.enabled = true }
            }
            if (NoiseSuppressor.isAvailable()) {
                noiseSuppressor = NoiseSuppressor.create(current.audioSessionId)?.also { it.enabled = true }
            }
            current.startRecording()
            val generation = captureGeneration.incrementAndGet()
            captureExecutor.execute {
                Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO)
                val buffer = ByteArray(1024) // Silero: 32 ms at 16 kHz, 16-bit mono.
                var vad: VadSilero? = null
                try {
                    val detector = VadSilero(
                        context = applicationContext,
                        sampleRate = SampleRate.SAMPLE_RATE_16K,
                        frameSize = FrameSize.FRAME_SIZE_512,
                        mode = Mode.AGGRESSIVE,
                        silenceDurationMs = 0,
                        speechDurationMs = 0)
                    vad = detector
                    var filled = 0
                    while (!destroyed && generation == captureGeneration.get()) {
                        val count = current.read(buffer, filled, buffer.size - filled)
                        if (count <= 0) {
                            if (generation == captureGeneration.get()) {
                                main.post { if (generation == captureGeneration.get()) sink?.error("CAPTURE", "Microphone stopped", null) }
                            }
                            break
                        }
                        filled += count
                        if (filled < buffer.size) continue
                        val bytes = buffer.copyOf()
                        filled = 0
                        val speech = detector.isSpeech(bytes)
                        main.post {
                            if (generation == captureGeneration.get()) {
                                sink?.success(mapOf("pcm" to bytes, "speech" to speech))
                            }
                        }
                    }
                } catch (_: Exception) {
                    main.post {
                        if (generation == captureGeneration.get()) sink?.error("CAPTURE", "Microphone stopped", null)
                    }
                } finally { vad?.close(); current.release() }
            }
        } catch (_: Exception) {
            stopRecording()
            sink?.error("CAPTURE", "Could not initialize microphone", null)
        }
    }

    private fun stopRecording() {
        captureGeneration.incrementAndGet()
        val current = record
        record = null
        try { current?.stop() } catch (_: Exception) {}
        echoCanceler?.release()
        echoCanceler = null
        noiseSuppressor?.release()
        noiseSuppressor = null
        // The capture worker owns release, avoiding release during a blocking read.
    }

    override fun onStop() {
        // Backstop for a paused Flutter isolate when Android hides the window.
        stopRecording()
        stopPlayback()
        super.onStop()
    }

    override fun onDestroy() {
        destroyed = true
        stopRecording()
        stopPlayback()
        synchronized(trackLock) { track?.release(); track = null }
        permissionResult?.success(false)
        permissionResult = null
        captureExecutor.shutdown()
        playbackExecutor.shutdown()
        super.onDestroy()
    }
}
