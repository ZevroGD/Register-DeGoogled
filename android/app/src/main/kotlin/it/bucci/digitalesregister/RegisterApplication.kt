package it.bucci.digitalesregister

import android.app.Application
import dev.fluttercommunity.workmanager.BackgroundEngineConfigurator
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class RegisterApplication : Application(), BackgroundEngineConfigurator {
    override fun onCreate() {
        super.onCreate()
        registerActivityLifecycleCallbacks(SchoolNotificationVisibility)
    }

    override fun configureBackgroundEngine(engine: FlutterEngine) {
        SchoolLocalNotificationsPlugin.install(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "dr/school_notifications")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isForeground" -> result.success(SchoolNotificationVisibility.isForeground)
                    "diagnostics" -> result.success(emptyMap<String, Any>())
                    else -> result.notImplemented()
                }
            }
    }
}
