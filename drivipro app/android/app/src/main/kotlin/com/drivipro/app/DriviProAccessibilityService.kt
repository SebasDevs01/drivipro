package com.drivipro.app

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Servicio de Accesibilidad nativo de DriviPro.
 * Escucha eventos únicamente de Uber Driver, DiDi Conductor, inDrive y Yango
 * para extraer tarifa, distancia y tiempo con Regex en <100ms.
 */
class DriviProAccessibilityService : AccessibilityService() {

    private lateinit var overlayManager: OverlayManager
    private var lastSignature: String = ""
    private var lastProcessedMs: Long = 0L

    companion object {
        private const val DEBOUNCE_MS = 1800L

        private val TARGET_PACKAGES = mapOf(
            "com.ubercab.driver" to "Uber Driver",
            "com.didiglobal.driver" to "DiDi Conductor",
            "sinet.startup.inDriver" to "inDrive",
            "ru.yandex.taximeter" to "Yango Pro"
        )

        // Regex robustos para monedas latinoamericanas ($ 12.500, $12,500, COP 18.000)
        private val FARE_REGEX = Regex("""(?:\$|COP|MXN|PEN|S/)\s*([0-9]{1,3}(?:[.,][0-9]{3})+|[0-9]+(?:[.,][0-9]{1,2})?)""", RegexOption.IGNORE_CASE)

        // Distancias en km o metros (ej: "3.4 km", "3,4 km", "500 m")
        private val KM_REGEX = Regex("""(\d+(?:[.,]\d+)?)\s*km\b""", RegexOption.IGNORE_CASE)
        private val METERS_REGEX = Regex("""(\d{2,4})\s*m\b""", RegexOption.IGNORE_CASE)

        // Tiempo estimado en minutos (ej: "12 min", "14 mins", "8 minutos")
        private val MIN_REGEX = Regex("""(\d{1,3})\s*(?:min|mins|minutos)\b""", RegexOption.IGNORE_CASE)

        // Callback hacia MainActivity para transmitir viajes al EventChannel de Flutter
        @Volatile
        var onTripAnalyzedListener: ((TripAnalysisResult) -> Unit)? = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        overlayManager = OverlayManager.getInstance(applicationContext)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        val packageName = event.packageName?.toString() ?: return
        val appSource = TARGET_PACKAGES[packageName] ?: return

        val rules = TripRuleConfig.load(applicationContext)
        if (!rules.copilotEnabled) return

        val rootNode = rootInActiveWindow ?: return
        val collectedText = StringBuilder()
        extractTextRecursively(rootNode, collectedText)
        rootNode.recycle()

        val rawText = collectedText.toString()
        if (rawText.isBlank()) return

        parseAndEvaluate(appSource, rawText, rules)
    }

    override fun onInterrupt() {
        if (::overlayManager.isInitialized) {
            overlayManager.hide()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        if (::overlayManager.isInitialized) {
            overlayManager.hide()
        }
    }

    private fun extractTextRecursively(node: AccessibilityNodeInfo?, out: StringBuilder) {
        if (node == null) return
        node.text?.let { text ->
            if (text.isNotBlank()) {
                out.append(text).append(' ')
            }
        }
        node.contentDescription?.let { desc ->
            if (desc.isNotBlank()) {
                out.append(desc).append(' ')
            }
        }
        for (i in 0 until node.childCount) {
            val child = node.getChild(i)
            extractTextRecursively(child, out)
            child?.recycle()
        }
    }

    private fun parseAndEvaluate(appSource: String, rawText: String, rules: TripRuleConfig) {
        val fareMatch = FARE_REGEX.find(rawText) ?: return
        val fare = parseLocalizedCurrency(fareMatch.groupValues[1]) ?: return
        if (fare < 1000.0) return

        // Extraer hasta dos distancias (recogida + viaje)
        val kmMatches = KM_REGEX.findAll(rawText)
            .mapNotNull { it.groupValues[1].replace(',', '.').toDoubleOrNull() }
            .toList()

        val metersMatches = METERS_REGEX.findAll(rawText)
            .mapNotNull { it.groupValues[1].toDoubleOrNull()?.div(1000.0) }
            .toList()

        val allDistances = kmMatches + metersMatches
        if (allDistances.isEmpty()) return

        val pickupKm = if (allDistances.size >= 2) allDistances[0] else 0.0
        val tripKm = if (allDistances.size >= 2) allDistances[1] else allDistances[0]

        val minutes = MIN_REGEX.findAll(rawText)
            .mapNotNull { it.groupValues[1].toDoubleOrNull() }
            .sum()
            .let { if (it > 0.0) it else (pickupKm + tripKm) * 2.5 }

        // Evitar procesar la misma oferta repetidamente en milisegundos
        val signature = "$appSource|$fare|$pickupKm|$tripKm|$minutes"
        val now = System.currentTimeMillis()
        if (signature == lastSignature && (now - lastProcessedMs) < DEBOUNCE_MS) {
            return
        }
        lastSignature = signature
        lastProcessedMs = now

        val result = TripCalculator.evaluate(
            appSource = appSource,
            fare = fare,
            pickupKm = pickupKm,
            tripKm = tripKm,
            totalMinutes = minutes,
            rules = rules
        )

        overlayManager.show(result)
        onTripAnalyzedListener?.invoke(result)
    }

    /**
     * Convierte formatos como "12.500" o "12,500" o "12500.50" a Double limpio.
     */
    private fun parseLocalizedCurrency(raw: String): Double? {
        val cleaned = raw.trim()
        // Si termina con .XXX o ,XXX (3 dígitos), el separador es de miles
        return if (Regex("""^\d{1,3}([.,]\d{3})+$""").matches(cleaned)) {
            cleaned.replace(".", "").replace(",", "").toDoubleOrNull()
        } else {
            cleaned.replace(",", ".").toDoubleOrNull()
        }
    }
}
