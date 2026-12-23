package com.belajar.belajar_flutter_get

import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var notificationSound: Ringtone? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rochis/notification_sound")
            .setMethodCallHandler { call, result ->
                if (call.method != "play") {
                    result.notImplemented()
                } else {
                    try {
                        notificationSound?.stop()
                        val uri = RingtoneManager.getActualDefaultRingtoneUri(
                            this, RingtoneManager.TYPE_NOTIFICATION
                        )
                        notificationSound = uri?.let { RingtoneManager.getRingtone(this, it) }
                        notificationSound?.apply {
                            audioAttributes = AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build()
                            play()
                        }
                        result.success(null)
                    } catch (e: RuntimeException) {
                        result.error("notification_sound", e.message, null)
                    }
                }
            }
    }
}
