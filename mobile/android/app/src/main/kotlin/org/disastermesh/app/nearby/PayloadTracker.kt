package org.disastermesh.app.nearby

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.withTimeoutOrNull
import java.util.concurrent.ConcurrentHashMap

/**
 * Tracks outgoing payloads until the transport reports the transfer result,
 * so that "sent" only ever means "the neighbour's radio confirmed it".
 */
class PayloadTracker(private val timeoutMs: Long = 20_000) {
    private data class Pending(val endpointId: String, val result: CompletableDeferred<Boolean>)

    private val pending = ConcurrentHashMap<Long, Pending>()

    val size: Int get() = pending.size

    fun register(payloadId: Long, endpointId: String) {
        pending[payloadId] = Pending(endpointId, CompletableDeferred())
    }

    /** Suspends until [complete] or [failEndpoint] resolves the payload, or the timeout passes. */
    suspend fun await(payloadId: Long): Boolean {
        val entry = pending[payloadId] ?: return false
        val result = withTimeoutOrNull(timeoutMs) { entry.result.await() } ?: false
        pending.remove(payloadId)
        return result
    }

    fun complete(payloadId: Long, success: Boolean) {
        pending[payloadId]?.result?.complete(success)
    }

    /** A disconnected endpoint will never confirm its outstanding payloads. */
    fun failEndpoint(endpointId: String) {
        pending.values.filter { it.endpointId == endpointId }.forEach { it.result.complete(false) }
    }

    fun failAll() {
        pending.values.forEach { it.result.complete(false) }
    }
}
