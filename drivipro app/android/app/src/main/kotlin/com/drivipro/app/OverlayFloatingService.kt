package com.drivipro.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

/**
 * Servicio en primer plano para mantener vivo el motor de overlay de DriviPro
 * mientras el conductor tiene activa la app de transporte.
 */
class OverlayFloatingService : Service() {

    companion object {
        private const val CHANNEL_ID = "drivipro_copilot_channel"
        private const val NOTIFICATION_ID = 4021

        fun start(context: Context) {
            val intent = Intent(context, OverlayFloatingService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, OverlayFloatingService::class.java))
        }
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(NOTIFICATION_ID, buildNotification())
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Copiloto DriviPro Activo",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Mantiene activo el análisis de rentabilidad en pantalla."
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("DriviPro Copiloto Activo")
            .setContentText("Analizando ofertas de viaje en tiempo real")
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(0xFF00D2FF.toInt())
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }
}
