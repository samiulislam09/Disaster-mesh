package org.disastermesh.app

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import org.disastermesh.app.nearby.NearbyBridge
import org.disastermesh.app.nearby.NearbyManager

/**
 * Process-wide owner of the single Flutter engine and the Nearby transport.
 *
 * The engine is not tied to the activity: the foreground service keeps the
 * process alive, so the Dart mesh engine keeps running when the UI is in the
 * background or destroyed. After a reboot or a process restart the service
 * creates the engine without any UI.
 */
class MeshRuntime private constructor(context: Context) {
    val manager = NearbyManager(context)
    val engine: FlutterEngine = FlutterEngine(context.applicationContext)
    private val bridge = NearbyBridge(context.applicationContext, manager, engine.dartExecutor.binaryMessenger)

    init {
        val loader = FlutterInjector.instance().flutterLoader()
        if (!loader.initialized()) {
            loader.startInitialization(context.applicationContext)
        }
        loader.ensureInitializationComplete(context.applicationContext, null)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "main"),
        )
    }

    companion object {
        @Volatile
        private var instance: MeshRuntime? = null

        /** Must be called on the main thread. */
        fun ensure(context: Context): MeshRuntime =
            instance ?: MeshRuntime(context.applicationContext).also { instance = it }

        fun peek(): MeshRuntime? = instance
    }
}
