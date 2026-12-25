package org.disastermesh.app

import org.disastermesh.app.nearby.NearbyEvent
import org.disastermesh.app.nearby.NearbyState
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class NearbyEventTest {
    @Test
    fun `events serialise with the type tag dart expects`() {
        assertEquals(
            mapOf("type" to "endpointFound", "endpointId" to "AB12", "name" to "DM1.0a1b2c3d.Rahim"),
            NearbyEvent.EndpointFound("AB12", "DM1.0a1b2c3d.Rahim").toMap(),
        )
        assertEquals(
            mapOf("type" to "connected", "endpointId" to "AB12", "incoming" to true),
            NearbyEvent.Connected("AB12", true).toMap(),
        )
        assertEquals("disconnected", NearbyEvent.Disconnected("AB12").toMap()["type"])
        assertEquals("endpointLost", NearbyEvent.EndpointLost("AB12").toMap()["type"])
        assertEquals("stopRequested", NearbyEvent.StopRequested.toMap()["type"])
        val failed = NearbyEvent.ConnectionFailed("AB12", "STATUS_ENDPOINT_IO_ERROR").toMap()
        assertEquals("STATUS_ENDPOINT_IO_ERROR", failed["reason"])
    }

    @Test
    fun `payload bytes pass through unchanged`() {
        val bytes = byteArrayOf(3, 0, 0, 0, 0, 1)
        val map = NearbyEvent.Payload("AB12", bytes).toMap()
        assertEquals("payload", map["type"])
        assertArrayEquals(bytes, map["bytes"] as ByteArray)
    }

    @Test
    fun `status carries the full transport state`() {
        val state = NearbyState(advertising = true, missingPermissions = listOf("p"))
        val map = NearbyEvent.Status(state).toMap()
        assertEquals("status", map["type"])
        assertEquals(true, map["advertising"])
        assertEquals(false, map["discovering"])
        assertEquals(listOf("p"), map["missingPermissions"])
    }

    @Test
    fun `availability reflects permissions and radios`() {
        assertTrue(NearbyState().available(locationRequired = true))
        assertFalse(NearbyState(missingPermissions = listOf("p")).available(false))
        assertFalse(NearbyState(bluetoothEnabled = false).available(false))
        assertFalse(NearbyState(locationEnabled = false).available(locationRequired = true))
        assertTrue(NearbyState(locationEnabled = false).available(locationRequired = false))
        // Wi-Fi off degrades bandwidth but Bluetooth links still work.
        assertTrue(NearbyState(wifiEnabled = false).available(false))
    }
}
