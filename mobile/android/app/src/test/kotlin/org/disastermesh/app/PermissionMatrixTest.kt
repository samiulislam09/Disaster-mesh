package org.disastermesh.app

import org.disastermesh.app.permissions.PermissionMatrix
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PermissionMatrixTest {
    @Test
    fun `android 11 and older need only fine location at runtime`() {
        for (sdk in listOf(26, 29, 30)) {
            assertEquals(listOf(PermissionMatrix.FINE_LOCATION), PermissionMatrix.transportPermissions(sdk))
        }
    }

    @Test
    fun `android 12 needs bluetooth permissions and fine location`() {
        for (sdk in listOf(31, 32)) {
            val required = PermissionMatrix.transportPermissions(sdk)
            assertTrue(required.contains(PermissionMatrix.BLUETOOTH_SCAN))
            assertTrue(required.contains(PermissionMatrix.BLUETOOTH_ADVERTISE))
            assertTrue(required.contains(PermissionMatrix.BLUETOOTH_CONNECT))
            assertTrue(required.contains(PermissionMatrix.FINE_LOCATION))
            assertFalse(required.contains(PermissionMatrix.NEARBY_WIFI_DEVICES))
        }
    }

    @Test
    fun `android 13 and newer need nearby wifi and no location for the transport`() {
        for (sdk in listOf(33, 34, 35, 36, 37)) {
            val required = PermissionMatrix.transportPermissions(sdk)
            assertTrue(required.contains(PermissionMatrix.NEARBY_WIFI_DEVICES))
            assertTrue(required.contains(PermissionMatrix.BLUETOOTH_SCAN))
            assertFalse(required.contains(PermissionMatrix.FINE_LOCATION))
        }
    }

    @Test
    fun `notification permission is runtime from android 13`() {
        assertFalse(PermissionMatrix.needsNotificationPermission(32))
        assertTrue(PermissionMatrix.needsNotificationPermission(33))
    }

    @Test
    fun `location switch matters only before android 13`() {
        assertTrue(PermissionMatrix.needsLocationServiceEnabled(31))
        assertFalse(PermissionMatrix.needsLocationServiceEnabled(33))
    }

    @Test
    fun `missing lists exactly the permissions not granted`() {
        val granted = setOf(PermissionMatrix.BLUETOOTH_SCAN, PermissionMatrix.BLUETOOTH_CONNECT)
        val missing = PermissionMatrix.missing(34) { it in granted }
        assertEquals(
            listOf(PermissionMatrix.BLUETOOTH_ADVERTISE, PermissionMatrix.NEARBY_WIFI_DEVICES),
            missing,
        )
        assertTrue(PermissionMatrix.missing(34) { true }.isEmpty())
    }
}
