package com.drivipro.plugin

import android.app.AlertDialog
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.widget.Toast
import androidx.core.content.FileProvider
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

class PluginVersionChecker(private val context: Context) {

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    companion object {
        private const val LATEST_RELEASE_API =
            "https://api.github.com/repos/SebasDevs01/drivipro/releases/latest"
        private const val PLUGIN_APK_NAME = "DriviPro-AD-Plugin.apk"
    }

    fun checkForUpdate() {
        Toast.makeText(context, "Buscando nueva versión...", Toast.LENGTH_SHORT).show()
        executor.execute {
            try {
                val url = URL(LATEST_RELEASE_API)
                val conn = (url.openConnection() as HttpURLConnection).apply {
                    requestMethod = "GET"
                    setRequestProperty("Accept", "application/vnd.github+json")
                    connectTimeout = 10000
                    readTimeout = 10000
                }
                if (conn.responseCode !in 200..299) {
                    showToast("No se pudo verificar actualizaciones (${conn.responseCode}).")
                    return@execute
                }

                val body = conn.inputStream.bufferedReader().use { it.readText() }
                val json = JSONObject(body)
                val tagName = json.optString("tag_name", "").removePrefix("v").trim()
                val assets = json.optJSONArray("assets")

                var downloadUrl: String? = null
                var assetUpdatedAt = ""
                if (assets != null) {
                    for (i in 0 until assets.length()) {
                        val asset = assets.getJSONObject(i)
                        if (asset.optString("name") == PLUGIN_APK_NAME) {
                            downloadUrl = asset.optString("browser_download_url")
                            assetUpdatedAt = asset.optString("updated_at", "")
                            break
                        }
                    }
                }

                val current = BuildConfig.VERSION_NAME.trim()
                val isNewer = isRemoteNewer(tagName, current) ||
                    isLatestReleaseAssetNewer(assetUpdatedAt)

                mainHandler.post {
                    if (isNewer && !downloadUrl.isNullOrBlank()) {
                        val label = if (tagName.equals("latest", ignoreCase = true) || tagName.isBlank()) {
                            "más reciente"
                        } else {
                            tagName
                        }
                        promptInstall(label, downloadUrl)
                    } else {
                        Toast.makeText(
                            context,
                            "Ya tienes la versión más reciente ($current).",
                            Toast.LENGTH_LONG
                        ).show()
                    }
                }
            } catch (_: Exception) {
                showToast("Error de conexión al buscar actualizaciones.")
            }
        }
    }

    private fun isLatestReleaseAssetNewer(updatedAtIso: String): Boolean {
        if (updatedAtIso.isBlank()) return false
        return try {
            val sdf = java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", java.util.Locale.US).apply {
                timeZone = java.util.TimeZone.getTimeZone("UTC")
            }
            val remoteTimeMs = sdf.parse(updatedAtIso)?.time ?: return false
            val pkgInfo = context.packageManager.getPackageInfo(context.packageName, 0)
            // Margen de 2 minutos sobre la última instalación local
            remoteTimeMs > (pkgInfo.lastUpdateTime + 120_000L)
        } catch (_: Exception) {
            false
        }
    }

    private fun isRemoteNewer(remote: String, local: String): Boolean {
        if (remote.isBlank() || remote == "latest") return false
        val rParts = remote.split(".").mapNotNull { it.toIntOrNull() }
        val lParts = local.split(".").mapNotNull { it.toIntOrNull() }
        if (rParts.isEmpty() || lParts.isEmpty()) return remote != local
        val maxLen = maxOf(rParts.size, lParts.size)
        for (i in 0 until maxLen) {
            val r = rParts.getOrElse(i) { 0 }
            val l = lParts.getOrElse(i) { 0 }
            if (r > l) return true
            if (r < l) return false
        }
        return false
    }

    private fun promptInstall(versionLabel: String, downloadUrl: String) {
        AlertDialog.Builder(context)
            .setTitle("Nueva versión disponible")
            .setMessage("Se encontró la versión $versionLabel de DriviPro AD Plugin. ¿Deseas descargarla e instalarla ahora?")
            .setPositiveButton("ACTUALIZAR") { _, _ ->
                downloadAndInstall(downloadUrl)
            }
            .setNegativeButton("MÁS TARDE", null)
            .show()
    }

    private fun downloadAndInstall(downloadUrl: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !context.packageManager.canRequestPackageInstalls()
        ) {
            Toast.makeText(
                context,
                "Autoriza la instalación de aplicaciones desconocidas para actualizar.",
                Toast.LENGTH_LONG
            ).show()
            try {
                context.startActivity(
                    Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES).apply {
                        data = Uri.parse("package:${context.packageName}")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                )
            } catch (_: Exception) {}
            return
        }

        Toast.makeText(context, "Descargando actualización...", Toast.LENGTH_SHORT).show()
        executor.execute {
            try {
                val outFile = File(context.cacheDir, PLUGIN_APK_NAME)
                val conn = (URL(downloadUrl).openConnection() as HttpURLConnection).apply {
                    instanceFollowRedirects = true
                    connectTimeout = 15000
                    readTimeout = 30000
                }
                conn.inputStream.use { input ->
                    FileOutputStream(outFile).use { output ->
                        input.copyTo(output)
                    }
                }

                mainHandler.post {
                    val apkUri = FileProvider.getUriForFile(
                        context,
                        "${context.packageName}.fileprovider",
                        outFile
                    )
                    val installIntent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(apkUri, "application/vnd.android.package-archive")
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    context.startActivity(installIntent)
                }
            } catch (_: Exception) {
                showToast("No se pudo descargar la actualización.")
            }
        }
    }

    private fun showToast(msg: String) {
        mainHandler.post {
            Toast.makeText(context, msg, Toast.LENGTH_SHORT).show()
        }
    }
}
