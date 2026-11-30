package com.drivipro.plugin

import android.Manifest
import android.app.AlertDialog
import android.content.ComponentName
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.text.TextUtils
import android.view.View
import android.widget.Button
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.material.switchmaterial.SwitchMaterial

class MainActivity : AppCompatActivity() {

    private lateinit var prefs: SharedPreferences

    // Top bar
    private lateinit var tvVersionDot: TextView
    private lateinit var tvVersion: TextView
    private lateinit var btnBuscarVersion: Button

    // Status
    private lateinit var tvEstado: TextView
    private lateinit var tvBadgeContador: TextView

    // Permission cards
    private lateinit var cardBateria: LinearLayout
    private lateinit var ivBateriaStatus: ImageView
    private lateinit var tvBateriaStatus: TextView

    private lateinit var cardOverlay: LinearLayout
    private lateinit var ivOverlayStatus: ImageView
    private lateinit var tvOverlayStatus: TextView

    private lateinit var cardAccesibilidad: LinearLayout
    private lateinit var ivAccStatus: ImageView
    private lateinit var tvAccStatus: TextView

    // OEM banner
    private lateinit var llXiaomiBanner: LinearLayout
    private lateinit var tvXiaomiMsg: TextView
    private lateinit var btnXiaomiConfig: Button

    // Audio toggle
    private lateinit var switchAudio: SwitchMaterial

    // Bottom buttons
    private lateinit var btnEstadoGlobal: Button
    private lateinit var btnAyuda: Button

    // Control de estado previo para detectar cuando recién se completan todos los permisos
    private var wasAllReady = false
    private var allReadyDialogShown = false

    companion object {
        const val PREFS_NAME = "plugin_prefs"
        const val PREF_WELCOME_SHOWN = "welcome_shown"
        const val PREF_AUDIO = "audio_notifications_enabled"
        const val PREF_ALL_READY_SHOWN = "all_ready_dialog_shown"
        private const val DRIVIPRO_PACKAGE = "com.drivipro.app"
        private const val REQ_POST_NOTIFICATIONS = 1001
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)

        bindViews()
        setupVersion()
        setupOemBanner()
        setupAudioToggle()
        setupButtons()
        requestNotificationPermissionIfNeeded()

        if (!prefs.getBoolean(PREF_WELCOME_SHOWN, false)) {
            showPermissionsExplanationDialog()
        }
    }

    override fun onResume() {
        super.onResume()
        updatePermissionStatus()
    }

    private fun bindViews() {
        tvVersionDot = findViewById(R.id.tvVersionDot)
        tvVersion = findViewById(R.id.tvVersion)
        btnBuscarVersion = findViewById(R.id.btnBuscarVersion)

        tvEstado = findViewById(R.id.tvEstado)
        tvBadgeContador = findViewById(R.id.tvBadgeContador)

        cardBateria = findViewById(R.id.cardBateria)
        ivBateriaStatus = findViewById(R.id.ivBateriaStatus)
        tvBateriaStatus = findViewById(R.id.tvBateriaStatus)

        cardOverlay = findViewById(R.id.cardOverlay)
        ivOverlayStatus = findViewById(R.id.ivOverlayStatus)
        tvOverlayStatus = findViewById(R.id.tvOverlayStatus)

        cardAccesibilidad = findViewById(R.id.cardAccesibilidad)
        ivAccStatus = findViewById(R.id.ivAccStatus)
        tvAccStatus = findViewById(R.id.tvAccStatus)

        llXiaomiBanner = findViewById(R.id.llXiaomiBanner)
        tvXiaomiMsg = findViewById(R.id.tvXiaomiMsg)
        btnXiaomiConfig = findViewById(R.id.btnXiaomiConfig)

        switchAudio = findViewById(R.id.switchAudio)
        btnEstadoGlobal = findViewById(R.id.btnEstadoGlobal)
        btnAyuda = findViewById(R.id.btnAyuda)
    }

    private fun setupVersion() {
        tvVersion.text = "Versión ${BuildConfig.VERSION_NAME}"
    }

    private fun setupOemBanner() {
        val manufacturer = Build.MANUFACTURER.uppercase()
        when {
            manufacturer.contains("XIAOMI") ||
                manufacturer.contains("REDMI") ||
                manufacturer.contains("POCO") -> {
                llXiaomiBanner.visibility = View.VISIBLE
                tvXiaomiMsg.text =
                    "Teléfono Xiaomi detectado: Para evitar que la accesibilidad se desactive, " +
                    "ve a Ajustes → Aplicaciones → DriviPro AD Plugin → Inicio automático → Activar."
                btnXiaomiConfig.setOnClickListener { openXiaomiAutoStart() }
            }
            manufacturer.contains("HONOR") || manufacturer.contains("HUAWEI") -> {
                llXiaomiBanner.visibility = View.VISIBLE
                tvXiaomiMsg.text =
                    "Teléfono Honor/Huawei detectado: Ve a Ajustes → Aplicaciones → DriviPro AD Plugin → " +
                    "Lanzamiento de la app → Gestionar manualmente → Activar inicio automático y ejecución en segundo plano."
                btnXiaomiConfig.setOnClickListener { openHuaweiAutoStart() }
            }
            else -> {
                llXiaomiBanner.visibility = View.GONE
            }
        }
    }

    private fun setupAudioToggle() {
        switchAudio.isChecked = prefs.getBoolean(PREF_AUDIO, true)
        switchAudio.setOnCheckedChangeListener { _, isChecked ->
            prefs.edit().putBoolean(PREF_AUDIO, isChecked).apply()
            if (isChecked) {
                PluginSoundManager.playConfirm(this)
            }
        }
    }

    private fun setupButtons() {
        btnBuscarVersion.setOnClickListener {
            PluginVersionChecker(this).checkForUpdate()
        }
        btnAyuda.setOnClickListener {
            startActivity(Intent(this, HelpActivity::class.java))
        }
        // btnEstadoGlobal: su click depende del estado actual (se gestiona en updatePermissionStatus)
        cardBateria.setOnClickListener { openBatteryOptimization() }
        cardOverlay.setOnClickListener { openOverlaySettings() }
        cardAccesibilidad.setOnClickListener { openAccessibilitySettings() }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(
                    this,
                    Manifest.permission.POST_NOTIFICATIONS
                ) != PackageManager.PERMISSION_GRANTED
            ) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQ_POST_NOTIFICATIONS
                )
            }
        }
    }

    // ─── Permission checks ──────────────────────────────────────────────────────

    private fun isBatteryOptimizationDisabled(): Boolean {
        val pm = getSystemService(POWER_SERVICE) as? PowerManager ?: return false
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    private fun isAccessibilityEnabled(): Boolean {
        val service = "$packageName/${PluginAccessibilityService::class.java.canonicalName}"
        val enabled = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabled)
        while (splitter.hasNext()) {
            if (splitter.next().equals(service, ignoreCase = true)) return true
        }
        return false
    }

    private fun updatePermissionStatus() {
        val battery = isBatteryOptimizationDisabled()
        val overlay = Settings.canDrawOverlays(this)
        val acc = isAccessibilityEnabled()
        val ready = listOf(battery, overlay, acc).count { it }
        val allReady = ready == 3

        tvEstado.text = "Estado: $ready/3 permisos listos"
        tvBadgeContador.text = "$ready/3 listos"

        fun applyCard(isReady: Boolean, ivStatus: ImageView, tvStatus: TextView) {
            if (isReady) {
                ivStatus.setImageResource(R.drawable.ic_check_circle)
                ivStatus.setColorFilter(ContextCompat.getColor(this, R.color.profit_green))
                tvStatus.text = "Listo"
                tvStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
            } else {
                ivStatus.setImageResource(R.drawable.ic_warning)
                ivStatus.setColorFilter(ContextCompat.getColor(this, R.color.alert_red))
                tvStatus.text = "Pendiente"
                tvStatus.setTextColor(ContextCompat.getColor(this, R.color.alert_red))
            }
        }

        applyCard(battery, ivBateriaStatus, tvBateriaStatus)
        applyCard(overlay, ivOverlayStatus, tvOverlayStatus)
        applyCard(acc, ivAccStatus, tvAccStatus)

        if (allReady) {
            // Botón principal: IR A DRIVIPRO (cian, habilitado)
            btnEstadoGlobal.text = "IR A DRIVIPRO →"
            btnEstadoGlobal.backgroundTintList =
                ContextCompat.getColorStateList(this, R.color.electric_cyan)
            btnEstadoGlobal.setTextColor(ContextCompat.getColor(this, R.color.deep_asphalt))
            btnEstadoGlobal.isEnabled = true
            btnEstadoGlobal.setOnClickListener { openDriviPro() }

            // Mostrar el popup ¡Todo listo! la primera vez que se detectan los 3 permisos
            if (!wasAllReady && !allReadyDialogShown) {
                allReadyDialogShown = true
                showAllReadyDialog()
            }
        } else {
            // Botón principal: FALTAN PERMISOS (rojo)
            btnEstadoGlobal.text = "FALTAN PERMISOS"
            btnEstadoGlobal.backgroundTintList =
                ContextCompat.getColorStateList(this, R.color.alert_red)
            btnEstadoGlobal.setTextColor(ContextCompat.getColor(this, R.color.text_primary))
            btnEstadoGlobal.isEnabled = true
            btnEstadoGlobal.setOnClickListener {
                when {
                    !battery -> openBatteryOptimization()
                    !overlay -> openOverlaySettings()
                    !acc     -> openAccessibilitySettings()
                }
            }
        }

        wasAllReady = allReady

        tvVersionDot.setTextColor(
            ContextCompat.getColor(
                this,
                if (allReady) R.color.profit_green else R.color.warning_amber
            )
        )
    }

    // ─── Dialogs ─────────────────────────────────────────────────────────────────

    /** Popup flotante "¡Todo está listo!" — aparece cuando se completan los 3 permisos */
    private fun showAllReadyDialog() {
        val dialogView = layoutInflater.inflate(R.layout.dialog_all_ready, null)
        val dialog = AlertDialog.Builder(this, R.style.DialogStyle)
            .setView(dialogView)
            .setCancelable(true)
            .create()

        // Botón IR A DRIVIPRO
        dialogView.findViewById<Button>(R.id.btnGoToDriviPro).setOnClickListener {
            dialog.dismiss()
            openDriviPro()
        }

        // Botón X para cerrar
        dialogView.findViewById<ImageView>(R.id.btnCloseAllReady).setOnClickListener {
            dialog.dismiss()
        }

        dialog.show()
        dialog.window?.setLayout(
            (resources.displayMetrics.widthPixels * 0.90).toInt(),
            android.view.ViewGroup.LayoutParams.WRAP_CONTENT
        )
    }

    private fun showPermissionsExplanationDialog() {
        val dialogView = layoutInflater.inflate(R.layout.dialog_permissions_explanation, null)
        val dialog = AlertDialog.Builder(this, R.style.DialogStyle)
            .setView(dialogView)
            .setCancelable(true)
            .create()
        dialogView.findViewById<Button>(R.id.btnEntendido).setOnClickListener {
            dialog.dismiss()
            showWelcomeDialog()
        }
        dialogView.findViewById<ImageView>(R.id.btnClosePermissions).setOnClickListener {
            dialog.dismiss()
            showWelcomeDialog()
        }
        dialog.show()
        dialog.window?.setLayout(
            (resources.displayMetrics.widthPixels * 0.92).toInt(),
            android.view.ViewGroup.LayoutParams.WRAP_CONTENT
        )
    }

    private fun showWelcomeDialog() {
        val dialogView = layoutInflater.inflate(R.layout.dialog_welcome, null)
        val dialog = AlertDialog.Builder(this, R.style.DialogStyle)
            .setView(dialogView)
            .setCancelable(true)
            .create()
        dialogView.findViewById<Button>(R.id.btnVerTutorial).setOnClickListener {
            openUrl("https://www.youtube.com/@DriviPro")
            dialog.dismiss()
        }
        dialogView.findViewById<ImageView>(R.id.btnCloseWelcome).setOnClickListener {
            dialog.dismiss()
        }
        dialog.show()
        dialog.window?.setLayout(
            (resources.displayMetrics.widthPixels * 0.92).toInt(),
            android.view.ViewGroup.LayoutParams.WRAP_CONTENT
        )
        prefs.edit().putBoolean(PREF_WELCOME_SHOWN, true).apply()
    }

    // ─── Navigation ───────────────────────────────────────────────────────────────

    /** Abre la app DriviPro si está instalada, si no abre Play Store / web */
    private fun openDriviPro() {
        // 1. Intentar abrir DriviPro directamente
        val launchIntent = packageManager.getLaunchIntentForPackage(DRIVIPRO_PACKAGE)
        if (launchIntent != null) {
            startActivity(launchIntent)
            return
        }
        // 2. Si no está instalada, abrir Play Store
        try {
            startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$DRIVIPRO_PACKAGE"))
            )
        } catch (_: Exception) {
            // 3. Fallback: abrir web
            openUrl("https://play.google.com/store/apps/details?id=$DRIVIPRO_PACKAGE")
        }
    }

    // ─── OEM Intent helpers ──────────────────────────────────────────────────────

    private fun openBatteryOptimization() {
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        } catch (_: Exception) {
            try {
                startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            } catch (_: Exception) {}
        }
    }

    private fun openOverlaySettings() {
        try {
            val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        } catch (_: Exception) {}
    }

    private fun openAccessibilitySettings() {
        try {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        } catch (_: Exception) {}
    }

    private fun openXiaomiAutoStart() {
        val candidates = listOf(
            ComponentName(
                "com.miui.securitycenter",
                "com.miui.permcenter.autostart.AutoStartManagementActivity"
            ),
            ComponentName(
                "com.miui.securitycenter",
                "com.miui.autostart.AutoStartManagementActivity"
            )
        )
        for (cn in candidates) {
            try {
                startActivity(Intent().apply { component = cn })
                return
            } catch (_: Exception) {}
        }
        openAppDetailsSettings()
    }

    private fun openHuaweiAutoStart() {
        val candidates = listOf(
            ComponentName(
                "com.huawei.systemmanager",
                "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"
            ),
            ComponentName(
                "com.huawei.systemmanager",
                "com.huawei.systemmanager.optimize.process.ProtectActivity"
            )
        )
        for (cn in candidates) {
            try {
                startActivity(Intent().apply { component = cn })
                return
            } catch (_: Exception) {}
        }
        openAppDetailsSettings()
    }

    private fun openAppDetailsSettings() {
        try {
            startActivity(
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            )
        } catch (_: Exception) {}
    }

    private fun openUrl(url: String) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        } catch (_: Exception) {}
    }
}
