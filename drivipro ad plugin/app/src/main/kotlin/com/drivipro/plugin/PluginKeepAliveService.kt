package com.drivipro.plugin

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat

/**
 * Servicio ligero en primer plano para impedir que MIUI/HyperOS o MagicOS
 * suspendan el proceso del AD Plugin en segundo plano.
 */
class PluginKeepAliveService : Service() {

    companion object {
        private const val CHANNEL_ID = "drivipro_ad_plugin_channel"
        private const val NOTIFICATION_ID = 5021

        fun start(context: Context) {
            try {
                val intent = Intent(context, PluginKeepAliveService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (_: Exception) {
                // Evita ForegroundServiceStartNotAllowedException en Android 12+ si la app está en segundo plano
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createChannel()
        promoteToForeground()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        promoteToForeground()
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun promoteToForeground() {
        try {
            val notification = buildNotification()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                ServiceCompat.startForeground(
                    this,
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (_: Exception) {
            stopSelf()
        }
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "DriviPro AD Plugin Activo",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Mantiene activo el puente de accesibilidad para Xiaomi y Honor."
            }
            getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("DriviPro AD Plugin Activo")
            .setContentText("Puente Xiaomi / Honor listo para detectar viajes")
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(0xFF00D2FF.toInt())
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }
}
