package com.drivipro.app

import android.content.Context
import android.content.SharedPreferences

/**
 * Niveles del semáforo de rentabilidad de DriviPro.
 */
enum class TripVerdict {
    ACCEPT,   // Verde (#00E676): Cumple el 100% de las reglas
    CAUTION,  // Amarillo (#FFB300): Cumple al menos el 80% de los umbrales
    REJECT    // Rojo (#FF3D57): Por debajo del 80%
}

/**
 * Reglas configuradas por el conductor y sincronizadas desde Flutter.
 */
data class TripRuleConfig(
    val minPricePerKm: Double = 2000.0,
    val minPricePerMin: Double = 600.0,
    val minFare: Double = 8000.0,
    val copilotEnabled: Boolean = false
) {
    companion object {
        private const val PREFS_NAME = "drivipro_native_rules"
        private const val KEY_MIN_KM = "min_price_per_km"
        private const val KEY_MIN_MIN = "min_price_per_min"
        private const val KEY_MIN_FARE = "min_fare"
        private const val KEY_ENABLED = "copilot_enabled"

        fun load(context: Context): TripRuleConfig {
            val prefs: SharedPreferences =
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            return TripRuleConfig(
                minPricePerKm = prefs.getFloat(KEY_MIN_KM, 2000f).toDouble(),
                minPricePerMin = prefs.getFloat(KEY_MIN_MIN, 600f).toDouble(),
                minFare = prefs.getFloat(KEY_MIN_FARE, 8000f).toDouble(),
                copilotEnabled = prefs.getBoolean(KEY_ENABLED, false)
            )
        }

        fun save(context: Context, config: TripRuleConfig) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit().apply {
                putFloat(KEY_MIN_KM, config.minPricePerKm.toFloat())
                putFloat(KEY_MIN_MIN, config.minPricePerMin.toFloat())
                putFloat(KEY_MIN_FARE, config.minFare.toFloat())
                putBoolean(KEY_ENABLED, config.copilotEnabled)
                apply()
            }
        }
    }
}

/**
 * Resultado inmutable del análisis de un viaje.
 */
data class TripAnalysisResult(
    val appSource: String,
    val fare: Double,
    val pickupKm: Double,
    val tripKm: Double,
    val totalKm: Double,
    val totalMinutes: Double,
    val pricePerKm: Double,
    val pricePerMin: Double,
    val verdict: TripVerdict,
    val timestampMs: Long = System.currentTimeMillis()
) {
    fun toMap(): Map<String, Any> = mapOf(
        "id" to timestampMs.toString(),
        "appSource" to appSource,
        "fare" to fare,
        "pickupKm" to pickupKm,
        "tripKm" to tripKm,
        "totalKm" to totalKm,
        "totalMinutes" to totalMinutes,
        "pricePerKm" to pricePerKm,
        "pricePerMin" to pricePerMin,
        "verdict" to verdict.name,
        "timestampMs" to timestampMs
    )
}

/**
 * Motor de cálculo de rentabilidad espejo de la implementación en Dart.
 * Ejecuta en <1ms para respuesta inmediata en el overlay.
 */
object TripCalculator {

    fun evaluate(
        appSource: String,
        fare: Double,
        pickupKm: Double,
        tripKm: Double,
        totalMinutes: Double,
        rules: TripRuleConfig
    ): TripAnalysisResult {
        // Protección contra valores negativos o división por cero
        val safeFare = fare.coerceAtLeast(0.0)
        val safePickup = pickupKm.coerceAtLeast(0.0)
        val safeTrip = tripKm.coerceAtLeast(0.0)
        val totalKm = (safePickup + safeTrip).coerceAtLeast(0.1)
        val safeMinutes = totalMinutes.coerceAtLeast(1.0)

        val pricePerKm = safeFare / totalKm
        val pricePerMin = safeFare / safeMinutes

        val verdict = when {
            pricePerKm >= rules.minPricePerKm &&
                pricePerMin >= rules.minPricePerMin &&
                safeFare >= rules.minFare -> TripVerdict.ACCEPT

            pricePerKm >= rules.minPricePerKm * 0.80 &&
                pricePerMin >= rules.minPricePerMin * 0.80 &&
                safeFare >= rules.minFare * 0.80 -> TripVerdict.CAUTION

            else -> TripVerdict.REJECT
        }

        return TripAnalysisResult(
            appSource = appSource,
            fare = safeFare,
            pickupKm = safePickup,
            tripKm = safeTrip,
            totalKm = totalKm,
            totalMinutes = safeMinutes,
            pricePerKm = pricePerKm,
            pricePerMin = pricePerMin,
            verdict = verdict
        )
    }
}
