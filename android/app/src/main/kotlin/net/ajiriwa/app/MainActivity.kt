package net.ajiriwa.app

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.webviewflutter.WebViewFlutterPlugin

class MainActivity : FlutterActivity() {
    private var pushTapChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 12+: drop the system splash at once instead of fading it. The app's first frame is
        // the same mark (SplashOverlay), so a fade only dimmed the logo for a moment.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { view -> view.remove() }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Explicitly register the webview_flutter plugin to fix the "unregistered type" error.
        flutterEngine.plugins.add(WebViewFlutterPlugin())
        super.configureFlutterEngine(flutterEngine)

        // Screens that show a locked CV switch the window's secure flag on, which stops screenshots,
        // screen recording and the app-switcher preview while they are open.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "net.ajiriwa.app/screen_security")
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    val secure = call.argument<Boolean>("secure") ?: false
                    runOnUiThread {
                        if (secure) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }

        // Notification taps: FCM puts the message's data (url, type, ...) in the extras of the intent
        // that opens this activity. The Firebase plugin's onMessageOpenedApp did not fire for taps with
        // the app in the background (Android 17), so the app reads them from here (PushService).
        pushTapChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "net.ajiriwa.app/push_tap")
            .also { channel ->
                channel.setMethodCallHandler { call, result ->
                    if (call.method == "initialTap") result.success(takePushTap(intent)) else result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takePushTap(intent)?.let { pushTapChannel?.invokeMethod("tap", it) }
    }

    /** The data of the push this intent opened from, or null; each tap is handed over once. */
    private fun takePushTap(intent: Intent?): Map<String, String>? {
        val extras = intent?.extras ?: return null
        val messageId = extras.getString("google.message_id") ?: return null
        val data = HashMap<String, String>()
        data["message_id"] = messageId
        for (key in extras.keySet()) {
            if (key.startsWith("google.") || key.startsWith("gcm.") || key == "from" || key == "collapse_key") continue
            @Suppress("DEPRECATION")
            val value = extras.get(key)
            if (value is String) data[key] = value
        }
        intent.removeExtra("google.message_id")
        return data
    }
}
