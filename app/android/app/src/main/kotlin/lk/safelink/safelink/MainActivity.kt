package lk.safelink.safelink

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Passes text from the Android share sheet to Flutter, once. */
// A fragment activity is needed for the biometric prompt.
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "safelink/share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takeSharedText") result.success(takeSharedText())
                else result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        channel?.invokeMethod("shared", null)
    }

    private fun takeSharedText(): String? {
        val current = intent ?: return null
        // Reopening from recent apps replays the old intent; ignore it.
        if (current.action != Intent.ACTION_SEND ||
            current.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        ) return null
        val text = current.getStringExtra(Intent.EXTRA_TEXT)
        current.removeExtra(Intent.EXTRA_TEXT)
        return text
    }
}
