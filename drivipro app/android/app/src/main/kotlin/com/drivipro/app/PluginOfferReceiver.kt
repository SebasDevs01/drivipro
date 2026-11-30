package com.drivipro.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Recibe ofertas de viaje detectadas por DriviPro AD Plugin (Xiaomi / Honor),
 * calcula la rentabilidad con las reglas activas y muestra la tarjeta flotante.
 */
class PluginOfferReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != "com.drivipro.app.ACTION_TRIP_OFFER") return

        val rules = TripRuleConfig.load(context)
        if (!rules.copilotEnabled) return

        val appSource = intent.getStringExtra("appSource") ?: "DriviPro Plugin"
        val fare = intent.getDoubleExtra("fare", 0.0)
        val pickupKm = intent.getDoubleExtra("pickupKm", 0.0)
        val tripKm = intent.getDoubleExtra("tripKm", 0.0)
        val totalMinutes = intent.getDoubleExtra("totalMinutes", 1.0)
        if (fare <= 0.0) return

        val result = TripCalculator.evaluate(
            appSource = appSource,
            fare = fare,
            pickupKm = pickupKm,
            tripKm = tripKm,
            totalMinutes = totalMinutes,
            rules = rules
        )

        OverlayManager(context.applicationContext).show(result)
        DriviProAccessibilityService.onTripAnalyzedListener?.invoke(result)
    }
}
