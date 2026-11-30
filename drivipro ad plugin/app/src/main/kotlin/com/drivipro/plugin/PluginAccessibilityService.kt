package com.drivipro.plugin

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Servicio de Accesibilidad del AD Plugin para Xiaomi (MIUI/HyperOS) y Honor (MagicOS).
 * Extrae las ofertas de Uber Driver, DiDi Conductor, inDrive y Yango en segundo plano
 * y las envía en tiempo real mediante Broadcast explícito a DriviPro (com.drivipro.app).
 */
class PluginAccessibilityService : AccessibilityService() {

    private var lastSignature: String = ""
    private var lastProcessedMs: Long = 0L

    companion object {
        private const val DEBOUNCE_MS = 1800L
        const val ACTION_PLUGIN_TRIP_OFFER = "com.drivipro.app.ACTION_TRIP_OFFER"
        const val TARGET_DRIVIPRO_PACKAGE = "com.drivipro.app"

        private val TARGET_PACKAGES = mapOf(
            "com.ubercab.driver" to "Uber Driver",
            "com.didiglobal.driver" to "DiDi Conductor",
            "sinet.startup.inDriver" to "inDrive",
            "ru.yandex.taximeter" to "Yango Pro"
        )

        private val FARE_REGEX = Regex(
            """(?:\$|COP|MXN|PEN|S/)\s*([0-9]{1,3}(?:[.,][0-9]{3})+|[0-9]+(?:[.,][0-9]{1,2})?)""",
            RegexOption.IGNORE_CASE
        )
        private val KM_REGEX = Regex("""(\d+(?:[.,]\d+)?)\s*km\b""", RegexOption.IGNORE_CASE)
        private val METERS_REGEX = Regex("""(\d{2,4})\s*m\b""", RegexOption.IGNORE_CASE)
        private val MIN_REGEX = Regex("""(\d{1,3})\s*(?:min|mins|minutos)\b""", RegexOption.IGNORE_CASE)
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        PluginKeepAliveService.start(applicationContext)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return
        val appSource = TARGET_PACKAGES[pkg] ?: return

        val root = rootInActiveWindow ?: return
        val sb = StringBuilder()
        extractText(root, sb)
        root.recycle()

        val rawText = sb.toString()
        if (rawText.isBlank()) return

        parseAndForward(appSource, rawText)
    }

    override fun onInterrupt() {}

    private fun extractText(node: AccessibilityNodeInfo?, out: StringBuilder) {
        if (node == null) return
        node.text?.let { if (it.isNotBlank()) out.append(it).append(' ') }
        node.contentDescription?.let { if (it.isNotBlank()) out.append(it).append(' ') }
        for (i in 0 until node.childCount) {
            val child = node.getChild(i)
            extractText(child, out)
            child?.recycle()
        }
    }

    private fun parseAndForward(appSource: String, rawText: String) {
        val fareMatch = FARE_REGEX.find(rawText) ?: return
        val fare = parseLocalizedCurrency(fareMatch.groupValues[1]) ?: return
        if (fare < 1000.0) return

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

        val signature = "$appSource|$fare|$pickupKm|$tripKm|$minutes"
        val now = System.currentTimeMillis()
        if (signature == lastSignature && (now - lastProcessedMs) < DEBOUNCE_MS) return
        lastSignature = signature
        lastProcessedMs = now

        val intent = Intent(ACTION_PLUGIN_TRIP_OFFER).apply {
            setPackage(TARGET_DRIVIPRO_PACKAGE)
            putExtra("appSource", appSource)
            putExtra("fare", fare)
            putExtra("pickupKm", pickupKm)
            putExtra("tripKm", tripKm)
            putExtra("totalMinutes", minutes)
        }
        sendBroadcast(intent)
        PluginSoundManager.playOfferAlert(applicationContext, appSource, fare)
    }

    private fun parseLocalizedCurrency(raw: String): Double? {
        val cleaned = raw.trim()
        return if (Regex("""^\d{1,3}([.,]\d{3})+$""").matches(cleaned)) {
            cleaned.replace(".", "").replace(",", "").toDoubleOrNull()
        } else {
            cleaned.replace(",", ".").toDoubleOrNull()
        }
    }
}
