package com.drivipro.plugin

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.Button
import androidx.appcompat.app.AppCompatActivity

class HelpActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_help)

        findViewById<Button>(R.id.btnVolver).setOnClickListener {
            finish()
        }

        findViewById<Button>(R.id.btnVideoXiaomi).setOnClickListener {
            openYoutube("https://www.youtube.com/@DriviPro")
        }

        findViewById<Button>(R.id.btnVideoZte).setOnClickListener {
            openYoutube("https://www.youtube.com/@DriviPro")
        }

        findViewById<Button>(R.id.btnVideoUniversal).setOnClickListener {
            openYoutube("https://www.youtube.com/@DriviPro")
        }

        findViewById<Button>(R.id.btnChatearIa).setOnClickListener {
            startActivity(Intent(this, AiChatActivity::class.java))
        }
    }

    private fun openYoutube(url: String) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        } catch (_: Exception) {}
    }
}
