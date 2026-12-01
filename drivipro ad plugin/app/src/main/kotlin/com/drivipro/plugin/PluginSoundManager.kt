package com.drivipro.plugin

import android.content.Context
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import java.util.Locale

object PluginSoundManager {

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingMessage: String? = null

    fun playConfirm(context: Context) {
        try {
            val tg = ToneGenerator(AudioManager.STREAM_NOTIFICATION, 80)
            tg.startTone(ToneGenerator.TONE_PROP_ACK, 160)
            Handler(Looper.getMainLooper()).postDelayed({
                try { tg.release() } catch (_: Exception) {}
            }, 250)
        } catch (_: Exception) {}
    }

    fun playOfferAlert(context: Context, appSource: String, fare: Double) {
        val prefs = context.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(MainActivity.PREF_AUDIO, true)) return

        try {
            val tg = ToneGenerator(AudioManager.STREAM_NOTIFICATION, 85)
            tg.startTone(ToneGenerator.TONE_PROP_BEEP2, 200)
            Handler(Looper.getMainLooper()).postDelayed({
                try { tg.release() } catch (_: Exception) {}
            }, 300)
        } catch (_: Exception) {}

        speak(context.applicationContext, "Oferta detectada en $appSource")
    }

    private fun speak(appContext: Context, message: String) {
        try {
            if (tts == null) {
                pendingMessage = message
                tts = TextToSpeech(appContext) { status ->
                    if (status == TextToSpeech.SUCCESS) {
                        tts?.language = Locale("es", "CO")
                        ttsReady = true
                        pendingMessage?.let { pending ->
                            pendingMessage = null
                            tts?.speak(pending, TextToSpeech.QUEUE_FLUSH, null, "drivipro_offer")
                        }
                    }
                }
            } else if (ttsReady) {
                tts?.speak(message, TextToSpeech.QUEUE_FLUSH, null, "drivipro_offer")
            } else {
                pendingMessage = message
            }
        } catch (_: Exception) {}
    }
}
