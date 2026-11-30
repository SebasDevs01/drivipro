package com.drivipro.plugin

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Reanuda el servicio de persistencia del AD Plugin cuando se reinicia el teléfono.
 */
class BootCompletedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            PluginKeepAliveService.start(context)
        }
    }
}
