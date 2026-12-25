package org.disastermesh.app.nearby

import android.content.Context
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import org.disastermesh.app.permissions.PermissionMatrix
import org.disastermesh.app.service.MeshForegroundService
import org.disastermesh.app.service.MeshPrefs

/**
 * Connects [NearbyManager] to Dart.
 *
 * Method channel `disastermesh/nearby`: commands, each answered when the
 * underlying operation finished. Event channel `disastermesh/nearby/events`:
 * discovery, connection, payload, error and status events.
 */
class NearbyBridge(
    private val context: Context,
    private val manager: NearbyManager,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val methods = MethodChannel(messenger, METHOD_CHANNEL)
    private val events = EventChannel(messenger, EVENT_CHANNEL)
    private var forwarding: Job? = null

    init {
        methods.setMethodCallHandler(this)
        events.setStreamHandler(this)
    }

    fun dispose() {
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        scope.cancel()
    }

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        forwarding?.cancel()
        forwarding = scope.launch {
            manager.events.collect { sink.success(it.toMap()) }
        }
        // Give a fresh listener the current state immediately.
        sink.success(NearbyEvent.Status(manager.state.value).toMap())
    }

    override fun onCancel(arguments: Any?) {
        forwarding?.cancel()
        forwarding = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        scope.launch {
            try {
                result.success(handle(call))
            } catch (e: NotImplementedError) {
                result.notImplemented()
            } catch (e: Exception) {
                result.error("nearby_error", e.message ?: e.javaClass.simpleName, null)
            }
        }
    }

    private suspend fun handle(call: MethodCall): Any? = when (call.method) {
        "startAdvertising" -> manager.startAdvertising(call.argument<String>("name")!!)
        "stopAdvertising" -> manager.stopAdvertising().let { true }
        "startDiscovery" -> manager.startDiscovery()
        "stopDiscovery" -> manager.stopDiscovery().let { true }
        "connect" -> manager.connect(call.argument<String>("endpointId")!!)
        "disconnect" -> manager.disconnect(call.argument<String>("endpointId")!!).let { true }
        "send" -> manager.send(
            call.argument<String>("endpointId")!!,
            call.argument<ByteArray>("bytes")!!,
        )
        "shutdown" -> manager.shutdown().let { true }
        "state" -> {
            manager.refreshEnvironment()
            manager.state.value.toMap()
        }
        "environment" -> mapOf(
            "sdkInt" to Build.VERSION.SDK_INT,
            "requiredPermissions" to PermissionMatrix.transportPermissions(Build.VERSION.SDK_INT),
            "missingPermissions" to manager.missingPermissions(),
            "needsNotificationPermission" to
                PermissionMatrix.needsNotificationPermission(Build.VERSION.SDK_INT),
            "needsLocationServiceEnabled" to
                PermissionMatrix.needsLocationServiceEnabled(Build.VERSION.SDK_INT),
            "playServicesAvailable" to manager.playServicesAvailable(),
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
        )
        "startService" -> {
            MeshPrefs.setEnabled(context, true)
            MeshForegroundService.start(context)
        }
        "stopService" -> {
            MeshPrefs.setEnabled(context, false)
            MeshForegroundService.stop(context)
            true
        }
        "serviceRunning" -> MeshForegroundService.running
        "updateNotification" -> {
            MeshForegroundService.updateStatus(
                context,
                call.argument<String>("title") ?: "",
                call.argument<String>("text") ?: "",
                call.argument<String>("stopLabel") ?: "Stop",
            )
            true
        }
        else -> throw NotImplementedError()
    }

    companion object {
        const val METHOD_CHANNEL = "disastermesh/nearby"
        const val EVENT_CHANNEL = "disastermesh/nearby/events"
    }
}
