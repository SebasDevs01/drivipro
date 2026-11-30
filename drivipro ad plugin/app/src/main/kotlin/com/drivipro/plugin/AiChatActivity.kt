package com.drivipro.plugin

import android.content.SharedPreferences
import android.os.Bundle
import android.util.Patterns
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.ImageView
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

    // Historial de conversación para Gemini (mantiene contexto)
    private val conversationHistory = mutableListOf<JSONObject>()

    companion object {
        private const val PREF_LINKED_CONTACT = "linked_drivipro_contact"

        private const val SYSTEM_PROMPT = """Eres Dani, el asistente de soporte oficial de DriviPro AD Plugin. Eres amable, cercano y conversacional — como un técnico de soporte real que habla con el conductor de forma natural, usando español latinoamericano informal. 
        
Cuando alguien te salude, salúdalo de vuelta de forma cálida. Cuando hagan chistes o comentarios informales, responde de manera amigable antes de ayudar con el problema técnico.

Especialidades:
- Configurar permisos en Xiaomi (MIUI/HyperOS), Honor, Huawei, Samsung, Motorola, ZTE
- Accesibilidad, Superposición, Optimización de batería
- Inicio automático en dispositivos OEM
- Notificaciones auditivas del AD Plugin
- Cuenta DriviPro y sincronización con apps de transporte (Uber, DiDi, inDrive, Yango)

Si el usuario aún no ha verificado su cuenta de DriviPro, pídele amablemente que ingrese su teléfono o correo arriba, pero de forma natural en la conversación, no como un bloqueo.

Responde siempre en español, de manera concisa y práctica. Nunca uses listas largas — prefiere respuestas cortas y directas como lo haría un humano en un chat de soporte."""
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

        // Mensaje de bienvenida de Dani
        if (verifiedContact == null) {
            appendBotMessage(
                "¡Hola! Soy Dani, tu asistente de soporte de DriviPro 👋 Estoy aquí para ayudarte con cualquier duda sobre los permisos del AD Plugin, tu teléfono o tu cuenta.\n\n" +
                "Para ayudarte mejor con temas de tu cuenta, ingresa tu número o correo de DriviPro en la barra de arriba 😊"
            )
        } else {
            appendBotMessage(
                "¡Hola de nuevo! Soy Dani 👋 Tu cuenta ($verifiedContact) ya está vinculada. ¿En qué te puedo ayudar hoy?"
            )
        }

        btnVerifyAccount.setOnClickListener {
            val input = etAccountContact.text.toString().trim()
            if (isValidPhoneOrEmail(input)) {
                verifiedContact = input
                prefs.edit().putString(PREF_LINKED_CONTACT, input).apply()
                updateAccountBanner()
                appendBotMessage("¡Perfecto! Cuenta verificada ✅ Ya puedo ayudarte con todo sobre tu cuenta DriviPro. ¿Qué problema tienes?")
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
            requestGeminiReply(query)
        }

        etMessage.setOnEditorActionListener { _, _, _ ->
            btnSend.performClick()
            true
        }
    }

    private fun isValidPhoneOrEmail(value: String): Boolean {
        if (value.isBlank()) return false
        if (Patterns.EMAIL_ADDRESS.matcher(value).matches()) return true
        val digits = value.filter { it.isDigit() }
        return digits.length in 7..15
    }

    private fun updateAccountBanner() {
        val contact = verifiedContact
        if (contact != null) {
            tvAccountStatus.text = "✓ Cuenta DriviPro: $contact"
            tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.profit_green))
            etAccountContact.visibility = View.GONE
            btnVerifyAccount.text = "CAMBIAR"
            btnVerifyAccount.setOnClickListener {
                verifiedContact = null
                prefs.edit().remove(PREF_LINKED_CONTACT).apply()
                etAccountContact.visibility = View.VISIBLE
                etAccountContact.setText("")
                btnVerifyAccount.text = "VERIFICAR"
                tvAccountStatus.text = "Vincula tu teléfono o correo de DriviPro"
                tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.text_secondary))
                btnVerifyAccount.setOnClickListener {
                    val input = etAccountContact.text.toString().trim()
                    if (isValidPhoneOrEmail(input)) {
                        verifiedContact = input
                        prefs.edit().putString(PREF_LINKED_CONTACT, input).apply()
                        updateAccountBanner()
                        appendBotMessage("¡Listo! Cuenta actualizada ✅ ¿Cómo te puedo ayudar?")
                    }
                }
            }
        } else {
            tvAccountStatus.text = "Vincula tu teléfono o correo de DriviPro"
            tvAccountStatus.setTextColor(ContextCompat.getColor(this, R.color.text_secondary))
        }
    }

    private fun requestGeminiReply(userQuery: String) {
        btnSend.isEnabled = false

        // Agregar mensaje del usuario al historial
        conversationHistory.add(
            JSONObject().apply {
                put("role", "user")
                put("parts", JSONArray().put(JSONObject().put("text", userQuery)))
            }
        )

        executor.execute {
            val reply = try {
                callGeminiWithHistory()
            } catch (_: Exception) {
                "Ups, tuve un problema de conexión 😅 Intenta de nuevo en un momento."
            }

            // Agregar respuesta del asistente al historial
            conversationHistory.add(
                JSONObject().apply {
                    put("role", "model")
                    put("parts", JSONArray().put(JSONObject().put("text", reply)))
                }
            )

            runOnUiThread {
                appendBotMessage(reply)
                btnSend.isEnabled = true
            }
        }
    }

    private fun callGeminiWithHistory(): String {
        val apiKey = BuildConfig.GEMINI_API_KEY
        val endpoint =
            "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey"

        val url = URL(endpoint)
        val conn = (url.openConnection() as HttpURLConnection).apply {
            requestMethod = "POST"
            setRequestProperty("Content-Type", "application/json; charset=UTF-8")
            connectTimeout = 15000
            readTimeout = 20000
            doOutput = true
        }

        // Contexto del usuario verificado
        val contactContext = if (verifiedContact != null)
            "El usuario tiene cuenta DriviPro verificada: ${verifiedContact}. "
        else
            "El usuario aún no ha verificado su cuenta de DriviPro. "

        val systemText = "$contactContext\n\n$SYSTEM_PROMPT"

        // Construir el payload con historial completo
        val contents = JSONArray()
        // Añadir el system prompt como primer turno del usuario/model
        contents.put(
            JSONObject().apply {
                put("role", "user")
                put("parts", JSONArray().put(JSONObject().put("text", systemText)))
            }
        )
        contents.put(
            JSONObject().apply {
                put("role", "model")
                put("parts", JSONArray().put(JSONObject().put("text", "Entendido. Estoy listo para ayudar como Dani.")))
            }
        )
        // Añadir historial de conversación
        for (msg in conversationHistory) {
            contents.put(msg)
        }

        val payload = JSONObject().apply {
            put("contents", contents)
            put(
                "generationConfig",
                JSONObject().apply {
                    put("temperature", 0.85)
                    put("maxOutputTokens", 400)
                    put("topP", 0.95)
                }
            )
        }

        OutputStreamWriter(conn.outputStream, Charsets.UTF_8).use {
            it.write(payload.toString())
        }

        if (conn.responseCode !in 200..299) {
            val errBody = conn.errorStream?.bufferedReader()?.use { it.readText() } ?: ""
            throw RuntimeException("HTTP ${conn.responseCode}: $errBody")
        }

        val responseText = conn.inputStream.bufferedReader().use { it.readText() }
        val json = JSONObject(responseText)
        val candidates = json.optJSONArray("candidates") ?: return "No obtuve respuesta del servidor."
        if (candidates.length() == 0) return "No obtuve respuesta del servidor."
        return candidates.getJSONObject(0)
            .getJSONObject("content")
            .getJSONArray("parts")
            .getJSONObject(0)
            .optString("text", "No pude generar una respuesta.")
            .trim()
    }

    private fun appendUserMessage(text: String) = addBubble(text, isUser = true)
    private fun appendBotMessage(text: String) = addBubble(text, isUser = false)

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
