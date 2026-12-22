package net.ajiriwa.app

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.webviewflutter.WebViewFlutterPlugin

class MainActivity : FlutterActivity() {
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
    }
}
