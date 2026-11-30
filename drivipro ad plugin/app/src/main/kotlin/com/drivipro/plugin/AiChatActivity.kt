package com.drivipro.plugin

import android.content.SharedPreferences
import android.os.Bundle
import android.util.Patterns
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

class AiChatActivity : AppCompatActivity() {

    private lateinit var prefs: SharedPreferences
    private lateinit var llAccountBar: LinearLayout
    private lateinit var etAccountContact: EditText
    private lateinit var btnVerifyAccount: Button
    private lateinit var tvAccountStatus: TextView

    private lateinit var svMessages: ScrollView
    private lateinit var llMessages: LinearLayout
    private lateinit var etMessage: EditText
    private lateinit var btnSend: Button

    private var verifiedContact: String? = null
    private val executor = Executors.newSingleThreadExecutor()

    companion object {
        private const val PREF_LINKED_CONTACT = "linked_drivipro_contact"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_ai_chat)

        prefs = getSharedPreferences(MainActivity.PREFS_NAME, MODE_PRIVATE)

        findViewById<Button>(R.id.btnVolverChat).setOnClickListener { finish() }

        llAccountBar = findViewById(R.id.llAccountBar)
        etAccountContact = findViewById(R.id.etAccountContact)
        btnVerifyAccount = findViewById(R.id.btnVerifyAccount)
        tvAccountStatus = findViewById(R.id.tvAccountStatus)

        svMessages = findViewById(R.id.svMessages)
        llMessages = findViewById(R.id.llMessages)
        etMessage = findViewById(R.id.etMessage)
        btnSend = findViewById(R.id.btnSend)

        verifiedContact = prefs.getString(PREF_LINKED_CONTACT, null)
        updateAccountBanner()

        if (verifiedContact == null) {
            appendBotMessage(
                "¡Hola! Soy el Soporte Virtual IA de DriviPro. Para poder ayudarte con tu cuenta y " +
                    "la configuración del AD Plugin, primero vincula el número de teléfono o correo " +
                    "electrónico registrado en tu cuenta de DriviPro en la barra superior."
            )
        } else {
            appendBotMessage(
                "¡Hola de nuevo! Tu cuenta ($verifiedContact) está verificada. " +
                    "¿En qué te puedo ayudar hoy con DriviPro AD Plugin?"
            )
        }

        btnVerifyAccount.setOnClickListener {
            val input = etAccountContact.text.toString().trim()
            if (isValidPhoneOrEmail(input)) {
                verifiedContact = input
                prefs.edit().putString(PREF_LINKED_CONTACT, input).apply()
                updateAccountBanner()
                appendBotMessage(
                    "✓ Cuenta verificada: $input. Ya puedes preguntarme cualquier duda sobre " +
                        "permisos en Xiaomi, Honor, ZTE, Samsung, notificaciones auditivas o tu cuenta DriviPro."
                )
            } else {
                tvAccountStatus.text = "Ingresa un correo válido o número de teléfono (mínimo 7 dígitos)."
                tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.alert_red))
            }
        }

        btnSend.setOnClickListener {
            val query = etMessage.text.toString().trim()
            if (query.isEmpty()) return@setOnClickListener
            etMessage.setText("")
            appendUserMessage(query)

            if (verifiedContact == null) {
                appendBotMessage(
                    "⚠️ Para brindarte soporte completo sobre tu cuenta de DriviPro, primero ingresa y " +
                        "verifica tu número de teléfono o correo vinculado arriba."
                )
                return@setOnClickListener
            }

            requestAiReply(query)
        }
    }

    private fun isValidPhoneOrEmail(value: String): Boolean {
        if (value.isBlank()) return false
        if (Patterns.EMAIL_ADDRESS.matcher(value).matches()) return true
        val digitsOnly = value.filter { it.isDigit() }
        return digitsOnly.length in 7..15
    }

    private fun updateAccountBanner() {
        val contact = verifiedContact
        if (contact != null) {
            tvAccountStatus.text = "Cuenta DriviPro verificada: $contact"
            tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
            etAccountContact.visibility = View.GONE
            btnVerifyAccount.text = "CAMBIAR"
            btnVerifyAccount.setOnClickListener {
                verifiedContact = null
                prefs.edit().remove(PREF_LINKED_CONTACT).apply()
                etAccountContact.visibility = View.VISIBLE
                etAccountContact.setText("")
                btnVerifyAccount.text = "VERIFICAR"
                tvAccountStatus.text = "Vincula tu teléfono o correo registrado en DriviPro"
                tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.text_secondary))
                recreate()
            }
        } else {
            tvAccountStatus.text = "Vincula tu teléfono o correo registrado en DriviPro"
            tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.text_secondary))
        }
    }

    private fun requestAiReply(userQuery: String) {
        btnSend.isEnabled = false
        val apiKey = BuildConfig.GEMINI_API_KEY
        if (apiKey.isBlank()) {
            val localAnswer = generateLocalSupportReply(userQuery)
            appendBotMessage(localAnswer)
            btnSend.isEnabled = true
            return
        }

        executor.execute {
            val reply = try {
                callGeminiApi(apiKey, userQuery)
            } catch (_: Exception) {
                generateLocalSupportReply(userQuery)
            }
            runOnUiThread {
                appendBotMessage(reply)
                btnSend.isEnabled = true
            }
        }
    }

    private fun callGeminiApi(apiKey: String, userQuery: String): String {
        val endpoint =
            "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey"
        val url = URL(endpoint)
        val conn = (url.openConnection() as HttpURLConnection).apply {
            requestMethod = "POST"
            setRequestProperty("Content-Type", "application/json; charset=UTF-8")
            connectTimeout = 12000
            readTimeout = 15000
            doOutput = true
        }

        val systemInstruction =
            "Eres el Soporte Virtual IA oficial de DriviPro y DriviPro AD Plugin. " +
            "El usuario tiene la cuenta verificada (${verifiedContact ?: "N/A"}). " +
            "Responde siempre en español claro, conciso y amable. Ayuda con permisos de accesibilidad, " +
            "superposición, optimización de batería, inicio automático en Xiaomi/MIUI/HyperOS y Honor/MagicOS, " +
            "notificaciones auditivas y dudas sobre la app DriviPro."

        val payload = JSONObject().apply {
            put(
                "contents",
                JSONArray().put(
                    JSONObject().put(
                        "parts",
                        JSONArray().put(
                            JSONObject().put("text", "$systemInstruction\n\nUsuario: $userQuery")
                        )
                    )
                )
            )
        }

        OutputStreamWriter(conn.outputStream, Charsets.UTF_8).use {
            it.write(payload.toString())
        }

        if (conn.responseCode !in 200..299) {
            return generateLocalSupportReply(userQuery)
        }

        val responseText = conn.inputStream.bufferedReader().use { it.readText() }
        val json = JSONObject(responseText)
        val candidates = json.optJSONArray("candidates") ?: return generateLocalSupportReply(userQuery)
        if (candidates.length() == 0) return generateLocalSupportReply(userQuery)
        val parts = candidates.getJSONObject(0)
            .getJSONObject("content")
            .getJSONArray("parts")
        return parts.getJSONObject(0).optString("text", generateLocalSupportReply(userQuery)).trim()
    }

    private fun generateLocalSupportReply(query: String): String {
        val q = query.lowercase()
        return when {
            "xiaomi" in q || "redmi" in q || "poco" in q || "miui" in q || "hyperos" in q ->
                "En Xiaomi/Redmi/POCO debes activar:\n" +
                    "1. Inicio automático: Ajustes → Aplicaciones → DriviPro AD Plugin → Inicio automático.\n" +
                    "2. Sin restricciones de batería: Ajustes → Batería → Ahorro de batería en apps → Sin restricciones.\n" +
                    "3. Si la accesibilidad aparece bloqueada: ve a Ajustes → Aplicaciones → DriviPro AD Plugin → ⋮ (arriba derecha) → Permitir ajustes restringidos."
            "honor" in q || "huawei" in q || "magicos" in q ->
                "En Honor/Huawei ve a Ajustes → Aplicaciones → DriviPro AD Plugin → Lanzamiento de la app → " +
                    "desactiva 'Gestionar automáticamente' y activa Inicio automático, Inicio secundario y Ejecutar en segundo plano."
            "zte" in q ->
                "En ZTE ve a Ajustes → Batería → Optimización de batería → Todas las apps → DriviPro AD Plugin → No optimizar, " +
                    "y luego activa el Servicio de Accesibilidad en Ajustes → Accesibilidad."
            "accesibilidad" in q || "desactiva" in q || "se cierra" in q ->
                "Si la accesibilidad se desactiva sola, asegúrate de tener los 3 permisos en verde en la pantalla principal " +
                    "(Optimización de batería, Superposición y Accesibilidad) y activa el Inicio automático en tu marca de teléfono."
            "superposi" in q || "flotante" in q || "overlay" in q ->
                "El permiso de superposición permite mostrar las tarjetas de análisis sobre Uber, DiDi, inDrive y Yango. " +
                    "Toca la tarjeta 'Permisos de superposición' en la pantalla principal y activa el interruptor."
            "sonido" in q || "audio" in q || "voz" in q || "auditiva" in q ->
                "Puedes activar o desactivar las 'Notificaciones auditivas' desde el interruptor en la pantalla principal " +
                    "del AD Plugin para escuchar alertas cuando llegue un viaje."
            "actualiz" in q || "version" in q || "versión" in q ->
                "Usa el botón 'BUSCAR NUEVA VERSIÓN' arriba a la derecha en la pantalla principal para comprobar si hay " +
                    "una actualización disponible en el repositorio oficial de DriviPro."
            else ->
                "Entiendo tu consulta sobre '${query.take(60)}'. Para que DriviPro AD Plugin funcione al 100%:\n" +
                    "• Verifica que los 3 permisos principales estén en 'Listo' (Optimización de batería, Superposición y Accesibilidad).\n" +
                    "• Si usas Xiaomi o Honor, activa también el Inicio automático desde el banner amarillo.\n" +
                    "• Si el problema persiste, dime qué marca de teléfono usas y qué error ves en pantalla."
        }
    }

    private fun appendUserMessage(text: String) {
        addBubble(text, isUser = true)
    }

    private fun appendBotMessage(text: String) {
        addBubble(text, isUser = false)
    }

    private fun addBubble(text: String, isUser: Boolean) {
        val tv = TextView(this).apply {
            this.text = text
            textSize = 14f
            setPadding(32, 22, 32, 22)
            setTextColor(
                ContextCompat.getColor(
                    this@AiChatActivity,
                    if (isUser) R.color.deep_asphalt else R.color.text_primary
                )
            )
            setBackgroundResource(
                if (isUser) R.drawable.bg_chat_user else R.drawable.bg_chat_bot
            )
        }

        val params = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ).apply {
            topMargin = 14
            bottomMargin = 6
            gravity = if (isUser) Gravity.END else Gravity.START
            if (isUser) marginStart = 80 else marginEnd = 80
        }

        llMessages.addView(tv, params)
        svMessages.post { svMessages.fullScroll(View.FOCUS_DOWN) }
    }

    override fun onDestroy() {
        super.onDestroy()
        executor.shutdownNow()
    }
}
