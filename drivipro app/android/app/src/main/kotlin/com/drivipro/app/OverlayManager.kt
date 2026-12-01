package com.drivipro.app

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import java.text.NumberFormat
import java.util.Locale
import kotlin.math.abs

/**
 * Administra la tarjeta flotante (Overlay) sobre aplicaciones de terceros.
 * Permite arrastrar la tarjeta, cerrarla al tocar la 'X' y la oculta automáticamente tras 8 segundos.
 */
class OverlayManager(private val context: Context) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private var overlayView: View? = null
    private var layoutParams: WindowManager.LayoutParams? = null

    private val autoHideRunnable = Runnable { hide() }

    companion object {
        private const val AUTO_HIDE_DELAY_MS = 8000L
        private const val COLOR_GREEN = "#00E676"
        private const val COLOR_AMBER = "#FFB300"
        private const val COLOR_RED = "#FF3D57"
        private const val COLOR_CARD_BG = "#F2151B26"

        @Volatile
        private var instance: OverlayManager? = null

        fun getInstance(context: Context): OverlayManager {
            return instance ?: synchronized(this) {
                instance ?: OverlayManager(context.applicationContext).also { instance = it }
            }
        }
    }

    /**
     * Muestra o actualiza la tarjeta flotante en el hilo principal (<100ms).
     */
    fun show(result: TripAnalysisResult) {
        mainHandler.post {
            if (!Settings.canDrawOverlays(context)) {
                return@post
            }

            if (overlayView == null) {
                createAndAttachView()
            }

            bindResult(result)

            // Reiniciar temporizador de auto-ocultado de 8 segundos
            mainHandler.removeCallbacks(autoHideRunnable)
            mainHandler.postDelayed(autoHideRunnable, AUTO_HIDE_DELAY_MS)
        }
    }

    /**
     * Oculta y remueve la vista flotante de forma segura.
     */
    fun hide() {
        mainHandler.post {
            mainHandler.removeCallbacks(autoHideRunnable)
            overlayView?.let { view ->
                try {
                    if (view.isAttachedToWindow) {
                        windowManager.removeView(view)
                    }
                } catch (_: IllegalArgumentException) {
                    // La vista ya había sido removida
                }
            }
            overlayView = null
            layoutParams = null
        }
    }

    @SuppressLint("InflateParams", "ClickableViewAccessibility")
    private fun createAndAttachView() {
        val inflater = LayoutInflater.from(context)
        val view = inflater.inflate(R.layout.layout_floating_card, null)

        val windowType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            windowType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            x = 0
            y = 140
        }

        // Soporte para arrastrar la tarjeta flotante o cerrarla con un toque
        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var isDragging = false

        view.setOnTouchListener { _, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = params.x
                    initialY = params.y
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    isDragging = false
                    true
                }

                MotionEvent.ACTION_MOVE -> {
                    val dx = (event.rawX - initialTouchX).toInt()
                    val dy = (event.rawY - initialTouchY).toInt()
                    if (abs(dx) > 10 || abs(dy) > 10) {
                        isDragging = true
                        params.x = initialX + dx
                        params.y = initialY + dy
                        try {
                            windowManager.updateViewLayout(view, params)
                        } catch (_: Exception) {
                        }
                    }
                    true
                }

                MotionEvent.ACTION_UP -> {
                    // Si fue un toque simple sin arrastrar, cierra el overlay
                    if (!isDragging) {
                        hide()
                    }
                    true
                }

                else -> false
            }
        }

        view.findViewById<View>(R.id.tv_close_overlay)?.setOnClickListener {
            hide()
        }

        try {
            windowManager.addView(view, params)
            overlayView = view
            layoutParams = params
        } catch (_: Exception) {
            overlayView = null
            layoutParams = null
        }
    }

    private fun bindResult(result: TripAnalysisResult) {
        val view = overlayView ?: return

        val tvAppSource = view.findViewById<TextView>(R.id.tv_app_source)
        val tvBadge = view.findViewById<TextView>(R.id.tv_verdict_badge)
        val tvFare = view.findViewById<TextView>(R.id.tv_fare)
        val tvDistanceTime = view.findViewById<TextView>(R.id.tv_distance_time)
        val tvPricePerKm = view.findViewById<TextView>(R.id.tv_price_per_km)
        val tvPricePerMin = view.findViewById<TextView>(R.id.tv_price_per_min)

        val currencyFormat = NumberFormat.getCurrencyInstance(Locale("es", "CO")).apply {
            maximumFractionDigits = 0
        }

        tvAppSource.text = result.appSource.uppercase(Locale.getDefault())
        tvFare.text = currencyFormat.format(result.fare)
        tvDistanceTime.text = String.format(
            Locale.US,
            "%.1f km • %.0f min",
            result.totalKm,
            result.totalMinutes
        )
        tvPricePerKm.text = "${currencyFormat.format(result.pricePerKm)}/km"
        tvPricePerMin.text = "${currencyFormat.format(result.pricePerMin)}/min"

        val (hexColor, label) = when (result.verdict) {
            TripVerdict.ACCEPT -> COLOR_GREEN to "ACEPTAR"
            TripVerdict.CAUTION -> COLOR_AMBER to "PRECAUCIÓN"
            TripVerdict.REJECT -> COLOR_RED to "RECHAZAR"
        }

        val accentColor = Color.parseColor(hexColor)
        tvBadge.text = label
        tvBadge.setTextColor(accentColor)

        // Actualizar borde dinámico de la tarjeta Carbon (#151B26)
        val cardBg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = 18f * context.resources.displayMetrics.density
            setColor(Color.parseColor(COLOR_CARD_BG))
            setStroke((2f * context.resources.displayMetrics.density).toInt(), accentColor)
        }
        view.background = cardBg

        // Actualizar fondo translúcido del badge del semáforo
        val badgeBg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = 999f
            setColor(Color.argb(38, Color.red(accentColor), Color.green(accentColor), Color.blue(accentColor)))
        }
        tvBadge.background = badgeBg
    }
}
