package com.pablo7843.qriatura

import android.app.StatusBarManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.graphics.drawable.Icon
import android.net.Uri
import android.net.wifi.WifiNetworkSuggestion
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

const val ACTION_SCAN = "com.pablo7843.qriatura.SCAN"
private const val ADD_WIFI = 7843
private const val MAX_TEXT = 4000

/** What Flutter cannot do by itself. The other end is lib/core/phone.dart. */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var arrival: Intent? = null
    private var wifiResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Coming back from the recent apps repeats the old intent, already seen
        val isRepeated = savedInstanceState != null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (!isRepeated) arrival = intent
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action != Intent.ACTION_SEND && intent.action != ACTION_SCAN) return
        arrival = intent
        channel?.invokeMethod("arrived", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qriatura/phone").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeShared" -> takeShared(result)
                    "connect" -> connect(call, result)
                    "addTile" -> addTile(result)
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun takeShared(result: MethodChannel.Result) {
        val intent = arrival
        arrival = null
        if (intent?.action != Intent.ACTION_SEND) return result.success(null)
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()?.take(MAX_TEXT)
        @Suppress("DEPRECATION")
        val image = intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
        thread {
            val path = image?.let(::copy)
            runOnUiThread { result.success(mapOf("text" to text, "image" to path)) }
        }
    }

    /** The other app only lends the picture, so it is copied to read it. */
    private fun copy(image: Uri): String? {
        // With file:// another app could point at the private files of this one
        if (image.scheme != "content") return null
        return try {
            val file = File(cacheDir, "shared")
            contentResolver.openInputStream(image)?.use { from -> file.outputStream().use { from.copyTo(it) } }
            file.path
        } catch (e: IOException) {
            Log.w("QRiatura", "Shared picture", e)
            null
        } catch (e: SecurityException) {
            Log.w("QRiatura", "Shared picture", e)
            null
        }
    }

    /** Asks the phone to save a network. Answers "saved", "cancelled" or "settings" if it has to be done by hand. */
    private fun connect(call: MethodCall, result: MethodChannel.Result) {
        val password = call.argument<String>("password").orEmpty()
        val type = call.argument<String>("type").orEmpty().uppercase()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && (password.isEmpty() || type in listOf("", "WPA", "WPA2", "SAE"))) {
            try {
                val network = WifiNetworkSuggestion.Builder()
                    .setSsid(call.argument<String>("name").orEmpty())
                    .setIsHiddenSsid(call.argument<Boolean>("isHidden") == true)
                    .apply {
                        if (type == "SAE") setWpa3Passphrase(password)
                        else if (password.isNotEmpty()) setWpa2Passphrase(password)
                    }
                    .build()
                val intent = Intent(Settings.ACTION_WIFI_ADD_NETWORKS)
                    .putParcelableArrayListExtra(Settings.EXTRA_WIFI_NETWORK_LIST, arrayListOf(network))
                wifiResult?.success("cancelled")
                wifiResult = result
                @Suppress("DEPRECATION")
                startActivityForResult(intent, ADD_WIFI)
                return
            } catch (e: IllegalArgumentException) {
                Log.w("QRiatura", "Network not valid", e)
            } catch (e: ActivityNotFoundException) {
                Log.w("QRiatura", "No screen to add networks", e)
            }
            wifiResult = null
        }
        openWifiSettings(result)
    }

    private fun openWifiSettings(result: MethodChannel.Result) {
        try {
            startActivity(Intent(Settings.ACTION_WIFI_SETTINGS))
        } catch (e: ActivityNotFoundException) {
            Log.w("QRiatura", "No wifi settings", e)
        }
        result.success("settings")
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != ADD_WIFI || Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        val result = wifiResult ?: return
        wifiResult = null
        if (resultCode != RESULT_OK) return result.success("cancelled")
        val good = listOf(Settings.ADD_WIFI_RESULT_SUCCESS, Settings.ADD_WIFI_RESULT_ALREADY_EXISTS)
        val codes = data?.getIntegerArrayListExtra(Settings.EXTRA_WIFI_NETWORK_RESULT_LIST).orEmpty()
        if (codes.isNotEmpty() && codes.all { it in good }) result.success("saved") else openWifiSettings(result)
    }

    /** Offers to put the button in the quick settings. False if the phone does not let apps offer it. */
    private fun addTile(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return result.success(false)
        getSystemService(StatusBarManager::class.java).requestAddTileService(
            ComponentName(this, ScanTile::class.java),
            getString(R.string.tile),
            Icon.createWithResource(this, R.drawable.ic_tile),
            mainExecutor,
        ) { code -> result.success(code < StatusBarManager.TILE_ADD_REQUEST_ERROR_MISMATCHED_PACKAGE) }
    }
}
