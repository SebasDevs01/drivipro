package com.drivipro.plugin

import android.annotation.SuppressLint
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.text.TextUtils
import android.widget.Button
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat

/**
 * Pantalla de configuración de DriviPro AD Plugin para dispositivos Xiaomi (MIUI/HyperOS)
 * y Honor (MagicOS). Permite habilitar todos los permisos necesarios en pocos toques.
 */
class MainActivity : AppCompatActivity() {

    companion object {
        const val DRIVIPRO_PACKAGE = "com.drivipro.app"
    }

    private lateinit var tvDeviceBadge: TextView
    private lateinit var tvDriviProStatus: TextView
    private lateinit var tvAccStatus: TextView
    private lateinit var tvOverlayStatus: TextView
    private lateinit var tvBatteryStatus: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        tvDeviceBadge = findViewById(R.id.tv_device_badge)
        tvDriviProStatus = findViewById(R.id.tv_drivipro_status)
        tvAccStatus = findViewById(R.id.tv_acc_status)
        tvOverlayStatus = findViewById(R.id.tv_overlay_status)
        tvBatteryStatus = findViewById(R.id.tv_battery_status)

        val manufacturer = Build.MANUFACTURER.uppercase()
        tvDeviceBadge.text = "Dispositivo detectado: $manufacturer ${Build.MODEL}"

        findViewById<Button>(R.id.btn_open_drivipro).setOnClickListener {
            openDriviProApp()
        }

        findViewById<Button>(R.id.btn_acc_settings).setOnClickListener {
            startActivity(
                Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        }

        findViewById<Button>(R.id.btn_overlay_settings).setOnClickListener {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        }

        findViewById<Button>(R.id.btn_battery_settings).setOnClickListener {
            requestBatteryOptimizationExemption()
        }

        findViewById<Button>(R.id.btn_autostart).setOnClickListener {
            openOemAutoStartSettings()
        }

        findViewById<Button>(R.id.btn_oem_perms).setOnClickListener {
            openOemOtherPermissions()
        }
    }

    override fun onResume() {
        super.onResume()
        refreshStatuses()
    }

    private fun refreshStatuses() {
        val driviProInstalled = isPackageInstalled(DRIVIPRO_PACKAGE)
        if (driviProInstalled) {
            tvDriviProStatus.text = "✓ DriviPro detectado y listo para recibir ofertas"
            tvDriviProStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
        } else {
            tvDriviProStatus.text = "⚠ Instala primero la app principal DriviPro"
            tvDriviProStatus.setTextColor(ContextCompat.getColor(this, R.color.warning_amber))
        }

        val accEnabled = isAccessibilityEnabled()
        if (accEnabled) {
            tvAccStatus.text = "Accesibilidad: ✓ Activo y leyendo en segundo plano"
            tvAccStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
            PluginKeepAliveService.start(applicationContext)
        } else {
            tvAccStatus.text = "Accesibilidad: ✕ Requiere activación"
            tvAccStatus.setTextColor(ContextCompat.getColor(this, R.color.alert_red))
        }

        val overlayGranted = Settings.canDrawOverlays(this)
        if (overlayGranted) {
            tvOverlayStatus.text = "Superposición: ✓ Permitida"
            tvOverlayStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
        } else {
            tvOverlayStatus.text = "Superposición: ✕ Pendiente"
            tvOverlayStatus.setTextColor(ContextCompat.getColor(this, R.color.alert_red))
        }

        val batteryIgnored = isIgnoringBatteryOptimizations()
        if (batteryIgnored) {
            tvBatteryStatus.text = "Batería sin restricciones: ✓ Optimizado"
            tvBatteryStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
        } else {
            tvBatteryStatus.text = "Batería sin restricciones: ⚠ Recomendado en Xiaomi/Honor"
            tvBatteryStatus.setTextColor(ContextCompat.getColor(this, R.color.warning_amber))
        }
    }

    private fun openDriviProApp() {
        val launchIntent = packageManager.getLaunchIntentForPackage(DRIVIPRO_PACKAGE)
        if (launchIntent != null) {
            startActivity(launchIntent)
        } else {
            Toast.makeText(
                this,
                "DriviPro no está instalado. Descárgalo desde drivipro.app",
                Toast.LENGTH_LONG
            ).show()
        }
    }

    @SuppressLint("BatteryLife")
    private fun requestBatteryOptimizationExemption() {
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        } catch (_: Exception) {
            openAppDetailsSettings()
        }
    }

    /**
     * Abre la pantalla nativa de Inicio Automático en Xiaomi (MIUI/HyperOS) u Honor/Huawei (MagicOS).
     */
    private fun openOemAutoStartSettings() {
        val candidates = listOf(
            ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            ComponentName("com.hihonor.systemmanager", "com.hihonor.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.appcontrol.activity.StartupAppControlActivity")
        )
        for (component in candidates) {
            try {
                val intent = Intent().apply {
                    this.component = component
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(intent)
                return
            } catch (_: Exception) {
                // Probar siguiente fabricante
            }
        }
        openAppDetailsSettings()
    }

    /**
     * Abre el editor de permisos avanzados de MIUI/HyperOS ("Mostrar ventanas emergentes en segundo plano").
     */
    private fun openOemOtherPermissions() {
        try {
            val intent = Intent("miui.intent.action.APP_PERM_EDITOR").apply {
                setClassName(
                    "com.miui.securitycenter",
                    "com.miui.permcenter.permissions.PermissionsEditorActivity"
                )
                putExtra("extra_pkgname", packageName)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            return
        } catch (_: Exception) {
        }
        openAppDetailsSettings()
    }

    private fun openAppDetailsSettings() {
        startActivity(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:$packageName")
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return false
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    private fun isPackageInstalled(pkg: String): Boolean {
        return try {
            packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
            true
        } catch (_: Exception) {
            try {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(pkg, 0)
                true
            } catch (_: Exception) {
                false
            }
        }
    }

    private fun isAccessibilityEnabled(): Boolean {
        val expected = ComponentName(this, PluginAccessibilityService::class.java)
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabledServices)
        while (splitter.hasNext()) {
            val comp = ComponentName.unflattenFromString(splitter.next())
            if (comp == expected) return true
        }
        return false
    }
}
