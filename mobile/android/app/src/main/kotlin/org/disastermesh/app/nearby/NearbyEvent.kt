package org.disastermesh.app.nearby

/** Events sent to Dart over the event channel. */
sealed class NearbyEvent {
    abstract fun toMap(): Map<String, Any?>

    data class EndpointFound(val endpointId: String, val name: String) : NearbyEvent() {
        override fun toMap() = mapOf("type" to "endpointFound", "endpointId" to endpointId, "name" to name)
    }

    data class EndpointLost(val endpointId: String) : NearbyEvent() {
        override fun toMap() = mapOf("type" to "endpointLost", "endpointId" to endpointId)
    }

    data class Connected(val endpointId: String, val incoming: Boolean) : NearbyEvent() {
        override fun toMap() =
            mapOf("type" to "connected", "endpointId" to endpointId, "incoming" to incoming)
    }

    data class Disconnected(val endpointId: String) : NearbyEvent() {
        override fun toMap() = mapOf("type" to "disconnected", "endpointId" to endpointId)
    }

    data class ConnectionFailed(val endpointId: String, val reason: String) : NearbyEvent() {
        override fun toMap() =
            mapOf("type" to "connectionFailed", "endpointId" to endpointId, "reason" to reason)
    }

    class Payload(val endpointId: String, val bytes: ByteArray) : NearbyEvent() {
        override fun toMap() = mapOf("type" to "payload", "endpointId" to endpointId, "bytes" to bytes)
    }

    data class Error(val kind: String, val message: String, val endpointId: String? = null) :
        NearbyEvent() {
        override fun toMap() =
            mapOf("type" to "error", "kind" to kind, "message" to message, "endpointId" to endpointId)
    }

    data class Status(val state: NearbyState) : NearbyEvent() {
        override fun toMap() = mapOf("type" to "status") + state.toMap()
    }

    /** The user pressed Stop in the foreground notification. */
    object StopRequested : NearbyEvent() {
        override fun toMap() = mapOf<String, Any?>("type" to "stopRequested")
    }
}

data class NearbyState(
    val advertising: Boolean = false,
    val discovering: Boolean = false,
    val bluetoothEnabled: Boolean = true,
    val wifiEnabled: Boolean = true,
    val locationEnabled: Boolean = true,
    val missingPermissions: List<String> = emptyList(),
    val connectedEndpoints: List<String> = emptyList(),
) {
    /** Radios and permissions the transport needs are present. */
    fun available(locationRequired: Boolean): Boolean =
        missingPermissions.isEmpty() && bluetoothEnabled && (!locationRequired || locationEnabled)

    fun toMap(): Map<String, Any?> = mapOf(
        "advertising" to advertising,
        "discovering" to discovering,
        "bluetoothEnabled" to bluetoothEnabled,
        "wifiEnabled" to wifiEnabled,
        "locationEnabled" to locationEnabled,
        "missingPermissions" to missingPermissions,
        "connectedEndpoints" to connectedEndpoints,
    )
}
