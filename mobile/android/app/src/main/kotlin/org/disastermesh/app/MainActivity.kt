package org.disastermesh.app

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Hosts the UI on the process-wide engine owned by [MeshRuntime] instead of
 * creating its own, so closing the activity does not stop the mesh.
 */
class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: Context): FlutterEngine =
        MeshRuntime.ensure(context.applicationContext).engine

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun onResume() {
        super.onResume()
        // Permissions or radio switches may have changed while in background.
        MeshRuntime.peek()?.manager?.refreshEnvironment()
    }
}
