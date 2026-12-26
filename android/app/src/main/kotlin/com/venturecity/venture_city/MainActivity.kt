package com.venturecity.venture_city

import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Bundle
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val channelName = "com.venturecity/audio"
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var toneGenerator: ToneGenerator? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        tts = TextToSpeech(this, this)
        try {
            toneGenerator = ToneGenerator(AudioManager.STREAM_MUSIC, 65)
        } catch (_: Exception) {
            toneGenerator = null
        }
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            tts?.language = Locale.US
            ttsReady = true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text") ?: ""
                        val rate = (call.argument<Double>("rate") ?: 0.92).toFloat()
                        if (ttsReady && text.isNotBlank()) {
                            tts?.setSpeechRate(rate.coerceIn(0.5f, 1.3f))
                            tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "vc_${System.currentTimeMillis()}")
                        }
                        result.success(true)
                    }
                    "stop" -> {
                        tts?.stop()
                        result.success(true)
                    }
                    "playSfx" -> {
                        val type = call.argument<String>("type") ?: "tap"
                        val tone = when (type) {
                            "success" -> ToneGenerator.TONE_PROP_ACK
                            "coin" -> ToneGenerator.TONE_PROP_BEEP2
                            "stamp" -> ToneGenerator.TONE_SUP_CONFIRM
                            "wrong" -> ToneGenerator.TONE_PROP_NACK
                            else -> ToneGenerator.TONE_PROP_BEEP
                        }
                        try {
                            toneGenerator?.startTone(tone, 110)
                        } catch (_: Exception) {
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        toneGenerator?.release()
        super.onDestroy()
    }
}
