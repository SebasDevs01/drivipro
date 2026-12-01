package com.drivipro.app

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Actividad principal de DriviPro.
 * Configura el puente bidireccional MethodChannel + EventChannel ("com.drivipro.app/engine")
 * entre Flutter y los servicios nativos de Android.
 */
class MainActivity : FlutterActivity() {

    companion object {
        private const val METHOD_CHANNEL = "com.drivipro.app/engine"
        private const val EVENT_CHANNEL = "com.drivipro.app/trips_stream"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null
    private lateinit var overlayManager: OverlayManager

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        overlayManager = OverlayManager.getInstance(applicationContext)

        // Canal de eventos para enviar viajes analizados en tiempo real hacia Flutter
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    DriviProAccessibilityService.onTripAnalyzedListener = { result ->
                        mainHandler.post {
                            try {
                                eventSink?.success(result.toMap())
                            } catch (_: Exception) {}
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                    DriviProAccessibilityService.onTripAnalyzedListener = null
                }
            })

        // Canal de métodos para reglas, estado de permisos y simulación de prueba
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkPermissions" -> {
                        result.success(
                            mapOf(
                                "overlayGranted" to Settings.canDrawOverlays(this),
                                "accessibilityGranted" to isAccessibilityServiceEnabled(this)
                            )
                        )
                    }

                    "openOverlaySettings" -> {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")
                        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    }

                    "openAccessibilitySettings" -> {
                        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    }

                    "updateRules" -> {
                        val minKm = call.argument<Double>("minPricePerKm") ?: 2000.0
                        val minMin = call.argument<Double>("minPricePerMin") ?: 600.0
                        val minFare = call.argument<Double>("minFare") ?: 8000.0
                        val enabled = call.argument<Boolean>("copilotEnabled") ?: false

                        val config = TripRuleConfig(
                            minPricePerKm = minKm,
                            minPricePerMin = minMin,
                            minFare = minFare,
                            copilotEnabled = enabled
                        )
                        TripRuleConfig.save(applicationContext, config)

                        if (enabled && Settings.canDrawOverlays(this)) {
                            OverlayFloatingService.start(applicationContext)
                        } else {
                            OverlayFloatingService.stop(applicationContext)
                            overlayManager.hide()
                        }
                        result.success(true)
                    }

                    "showTestOverlay" -> {
                        val fare = call.argument<Double>("fare") ?: 18500.0
                        val pickupKm = call.argument<Double>("pickupKm") ?: 1.2
                        val tripKm = call.argument<Double>("tripKm") ?: 5.0
                        val minutes = call.argument<Double>("totalMinutes") ?: 14.0
                        val appSource = call.argument<String>("appSource") ?: "Uber Driver"

                        if (!Settings.canDrawOverlays(this)) {
                            result.error("NO_OVERLAY_PERMISSION", "Permiso de superposición no concedido", null)
                            return@setMethodCallHandler
                        }

                        val rules = TripRuleConfig.load(applicationContext)
                        val analysis = TripCalculator.evaluate(
                            appSource = appSource,
                            fare = fare,
                            pickupKm = pickupKm,
                            tripKm = tripKm,
                            totalMinutes = minutes,
                            rules = rules
                        )
                        overlayManager.show(analysis)
                        eventSink?.success(analysis.toMap())
                        result.success(analysis.toMap())
                    }

                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Verifica si DriviProAccessibilityService está habilitado en el sistema Android.
     */
    private fun isAccessibilityServiceEnabled(context: Context): Boolean {
        val expectedComponent = ComponentName(context, DriviProAccessibilityService::class.java)
        val enabledServices = Settings.Secure.getString(
            context.contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabledServices)
        while (splitter.hasNext()) {
            val componentString = splitter.next()
            val enabledComponent = ComponentName.unflattenFromString(componentString)
            if (enabledComponent == expectedComponent) {
                return true
            }
        }
        return false
    }
}
