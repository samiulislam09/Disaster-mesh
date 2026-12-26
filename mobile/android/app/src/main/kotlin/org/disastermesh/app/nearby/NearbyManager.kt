package org.disastermesh.app.nearby

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.wifi.WifiManager
import android.os.Build
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailability
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.ConnectionsStatusCodes
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import com.google.android.gms.nearby.connection.Strategy
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.channels.BufferOverflow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await
import org.disastermesh.app.permissions.PermissionMatrix
import java.util.concurrent.ConcurrentHashMap

/**
 * Nearby Connections link transport (P2P_CLUSTER).
 *
 * This class only moves opaque byte payloads between neighbouring devices.
 * Routing, multi-hop forwarding, authentication and encryption of messages
 * are implemented in Dart; Nearby Connections provides none of them.
 *
 * Incoming connections are accepted automatically. The Nearby authentication
 * token is not shown to the user: peers are authenticated afterwards by the
 * DMP challenge-response handshake.
 */
class NearbyManager(context: Context) {
    private val appContext = context.applicationContext
    private val client: ConnectionsClient = Nearby.getConnectionsClient(appContext)
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val tracker = PayloadTracker()

    /** Endpoint id → whether the remote side initiated the connection. */
    private val pendingIncoming = ConcurrentHashMap<String, Boolean>()
    private val connected = ConcurrentHashMap.newKeySet<String>()

    private val _state = MutableStateFlow(NearbyState())
    val state: StateFlow<NearbyState> = _state.asStateFlow()

    private val _events = MutableSharedFlow<NearbyEvent>(
        extraBufferCapacity = 512,
        onBufferOverflow = BufferOverflow.DROP_OLDEST,
    )
    val events: SharedFlow<NearbyEvent> = _events.asSharedFlow()

    private var localName: String? = null
    private var receiverRegistered = false

    private val radioReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            refreshEnvironment()
        }
    }

    init {
        scope.launch { state.collect { _events.tryEmit(NearbyEvent.Status(it)) } }
        refreshEnvironment()
    }

    fun emit(event: NearbyEvent) {
        _events.tryEmit(event)
    }

    // ------------------------------------------------------------ environment

    fun missingPermissions(): List<String> =
        PermissionMatrix.missing(Build.VERSION.SDK_INT) { permission ->
            ContextCompat.checkSelfPermission(appContext, permission) == PackageManager.PERMISSION_GRANTED
        }

    fun playServicesAvailable(): Boolean =
        GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(appContext) ==
            ConnectionResult.SUCCESS

    fun refreshEnvironment() {
        val bluetooth = (appContext.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)
            ?.adapter?.isEnabled ?: false
        val wifi = (appContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager)
            ?.isWifiEnabled ?: false
        val location = (appContext.getSystemService(Context.LOCATION_SERVICE) as? LocationManager)
            ?.let { LocationManagerCompat.isLocationEnabled(it) } ?: false
        _state.update {
            it.copy(
                bluetoothEnabled = bluetooth,
                wifiEnabled = wifi,
                locationEnabled = location,
                missingPermissions = missingPermissions(),
            )
        }
    }

    private fun watchRadios() {
        if (receiverRegistered) return
        val filter = IntentFilter().apply {
            addAction(BluetoothAdapter.ACTION_STATE_CHANGED)
            addAction(WifiManager.WIFI_STATE_CHANGED_ACTION)
            addAction(LocationManager.MODE_CHANGED_ACTION)
        }
        ContextCompat.registerReceiver(
            appContext,
            radioReceiver,
            filter,
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        receiverRegistered = true
    }

    private fun unwatchRadios() {
        if (!receiverRegistered) return
        runCatching { appContext.unregisterReceiver(radioReceiver) }
        receiverRegistered = false
    }

    /** Returns an error event when the transport cannot run right now. */
    private fun preflight(): NearbyEvent.Error? {
        refreshEnvironment()
        val s = _state.value
        return when {
            !playServicesAvailable() ->
                NearbyEvent.Error("playServicesUnavailable", "Google Play services is not available")
            s.missingPermissions.isNotEmpty() ->
                NearbyEvent.Error("permissionDenied", s.missingPermissions.joinToString(","))
            !s.bluetoothEnabled -> NearbyEvent.Error("bluetoothDisabled", "Bluetooth is turned off")
            PermissionMatrix.needsLocationServiceEnabled(Build.VERSION.SDK_INT) && !s.locationEnabled ->
                NearbyEvent.Error("locationDisabled", "Location is turned off")
            else -> null
        }
    }

    // ------------------------------------------------------------ advertising

    suspend fun startAdvertising(name: String): Boolean {
        // Before the preflight, so that a start refused because Bluetooth is
        // off still notices when it is turned on.
        watchRadios()
        preflight()?.let { emit(it); return false }
        localName = name
        return try {
            client.startAdvertising(
                name,
                SERVICE_ID,
                lifecycleCallback,
                AdvertisingOptions.Builder().setStrategy(STRATEGY).build(),
            ).await()
            _state.update { it.copy(advertising = true) }
            true
        } catch (e: ApiException) {
            if (e.statusCode == ConnectionsStatusCodes.STATUS_ALREADY_ADVERTISING) {
                _state.update { it.copy(advertising = true) }
                true
            } else {
                emit(NearbyEvent.Error("advertisingFailed", describe(e)))
                false
            }
        }
    }

    fun stopAdvertising() {
        client.stopAdvertising()
        _state.update { it.copy(advertising = false) }
    }

    // -------------------------------------------------------------- discovery

    suspend fun startDiscovery(): Boolean {
        // Before the preflight, so that a start refused because Bluetooth is
        // off still notices when it is turned on.
        watchRadios()
        preflight()?.let { emit(it); return false }
        return try {
            client.startDiscovery(
                SERVICE_ID,
                discoveryCallback,
                DiscoveryOptions.Builder().setStrategy(STRATEGY).build(),
            ).await()
            _state.update { it.copy(discovering = true) }
            true
        } catch (e: ApiException) {
            if (e.statusCode == ConnectionsStatusCodes.STATUS_ALREADY_DISCOVERING) {
                _state.update { it.copy(discovering = true) }
                true
            } else {
                emit(NearbyEvent.Error("discoveryFailed", describe(e)))
                false
            }
        }
    }

    fun stopDiscovery() {
        client.stopDiscovery()
        _state.update { it.copy(discovering = false) }
    }

    // ------------------------------------------------------------ connections

    suspend fun connect(endpointId: String): Boolean {
        val name = localName ?: return false
        if (connected.contains(endpointId)) return true
        return try {
            client.requestConnection(name, endpointId, lifecycleCallback).await()
            true
        } catch (e: ApiException) {
            when (e.statusCode) {
                ConnectionsStatusCodes.STATUS_ALREADY_CONNECTED_TO_ENDPOINT -> true
                else -> {
                    emit(NearbyEvent.ConnectionFailed(endpointId, describe(e)))
                    false
                }
            }
        }
    }

    fun disconnect(endpointId: String) {
        client.disconnectFromEndpoint(endpointId)
        // Nearby does not call onDisconnected for a local disconnect.
        if (connected.remove(endpointId)) {
            tracker.failEndpoint(endpointId)
            publishConnected()
            emit(NearbyEvent.Disconnected(endpointId))
        }
    }

    suspend fun send(endpointId: String, bytes: ByteArray): Boolean {
        if (!connected.contains(endpointId)) return false
        if (bytes.size > MAX_PAYLOAD_BYTES) {
            emit(NearbyEvent.Error("sendFailed", "payload too large", endpointId))
            return false
        }
        val payload = Payload.fromBytes(bytes)
        tracker.register(payload.id, endpointId)
        return try {
            client.sendPayload(endpointId, payload).await()
            tracker.await(payload.id)
        } catch (e: ApiException) {
            tracker.complete(payload.id, false)
            tracker.await(payload.id)
            false
        }
    }

    /** Stops everything and drops all links. */
    fun shutdown() {
        client.stopAdvertising()
        client.stopDiscovery()
        client.stopAllEndpoints()
        tracker.failAll()
        val previous = connected.toList()
        connected.clear()
        pendingIncoming.clear()
        previous.forEach { emit(NearbyEvent.Disconnected(it)) }
        unwatchRadios()
        _state.update {
            it.copy(advertising = false, discovering = false, connectedEndpoints = emptyList())
        }
    }

    private fun publishConnected() {
        _state.update { it.copy(connectedEndpoints = connected.toList().sorted()) }
    }

    // -------------------------------------------------------------- callbacks

    private val discoveryCallback = object : EndpointDiscoveryCallback() {
        override fun onEndpointFound(endpointId: String, info: DiscoveredEndpointInfo) {
            if (info.serviceId != SERVICE_ID) return
            emit(NearbyEvent.EndpointFound(endpointId, info.endpointName))
        }

        override fun onEndpointLost(endpointId: String) {
            emit(NearbyEvent.EndpointLost(endpointId))
        }
    }

    private val lifecycleCallback = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpointId: String, info: ConnectionInfo) {
            pendingIncoming[endpointId] = info.isIncomingConnection
            client.acceptConnection(endpointId, payloadCallback).addOnFailureListener { e ->
                pendingIncoming.remove(endpointId)
                emit(NearbyEvent.ConnectionFailed(endpointId, e.message ?: "accept failed"))
            }
        }

        override fun onConnectionResult(endpointId: String, resolution: ConnectionResolution) {
            val incoming = pendingIncoming.remove(endpointId) ?: false
            if (resolution.status.isSuccess) {
                connected.add(endpointId)
                publishConnected()
                emit(NearbyEvent.Connected(endpointId, incoming))
            } else {
                emit(
                    NearbyEvent.ConnectionFailed(
                        endpointId,
                        ConnectionsStatusCodes.getStatusCodeString(resolution.status.statusCode),
                    ),
                )
            }
        }

        override fun onDisconnected(endpointId: String) {
            connected.remove(endpointId)
            tracker.failEndpoint(endpointId)
            publishConnected()
            emit(NearbyEvent.Disconnected(endpointId))
        }
    }

    private val payloadCallback = object : PayloadCallback() {
        override fun onPayloadReceived(endpointId: String, payload: Payload) {
            if (payload.type != Payload.Type.BYTES) return
            val bytes = payload.asBytes() ?: return
            emit(NearbyEvent.Payload(endpointId, bytes))
        }

        override fun onPayloadTransferUpdate(endpointId: String, update: PayloadTransferUpdate) {
            when (update.status) {
                PayloadTransferUpdate.Status.SUCCESS -> tracker.complete(update.payloadId, true)
                PayloadTransferUpdate.Status.FAILURE,
                PayloadTransferUpdate.Status.CANCELED,
                -> tracker.complete(update.payloadId, false)
                else -> Unit
            }
        }
    }

    private fun describe(e: ApiException): String =
        ConnectionsStatusCodes.getStatusCodeString(e.statusCode)

    companion object {
        /** Identifies DisasterMesh devices to each other during discovery. */
        const val SERVICE_ID = "org.disastermesh.dmp.v1"

        /** Nearby limit for BYTES payloads. DMP frames are at most 4400 bytes. */
        const val MAX_PAYLOAD_BYTES = 32_768

        val STRATEGY: Strategy = Strategy.P2P_CLUSTER
    }
}
