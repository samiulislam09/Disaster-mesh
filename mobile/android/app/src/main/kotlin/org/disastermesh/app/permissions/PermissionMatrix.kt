package org.disastermesh.app.permissions

/**
 * Runtime permissions the mesh transport needs, by Android API level.
 *
 * Kept free of Android framework types so it can be unit tested on the JVM.
 * Permission names are the platform constants written out as strings.
 *
 * Source: Nearby Connections permission requirements per API level.
 */
object PermissionMatrix {
    const val FINE_LOCATION = "android.permission.ACCESS_FINE_LOCATION"
    const val BLUETOOTH_ADVERTISE = "android.permission.BLUETOOTH_ADVERTISE"
    const val BLUETOOTH_CONNECT = "android.permission.BLUETOOTH_CONNECT"
    const val BLUETOOTH_SCAN = "android.permission.BLUETOOTH_SCAN"
    const val NEARBY_WIFI_DEVICES = "android.permission.NEARBY_WIFI_DEVICES"
    const val POST_NOTIFICATIONS = "android.permission.POST_NOTIFICATIONS"

    /** Permissions without which advertising and discovery cannot start. */
    fun transportPermissions(sdkInt: Int): List<String> = when {
        // Android 13+: Bluetooth runtime permissions plus nearby Wi-Fi; no
        // location permission is needed for the transport itself.
        sdkInt >= 33 -> listOf(
            BLUETOOTH_ADVERTISE,
            BLUETOOTH_CONNECT,
            BLUETOOTH_SCAN,
            NEARBY_WIFI_DEVICES,
        )
        // Android 12 / 12L: Bluetooth runtime permissions, and Wi-Fi
        // scanning still requires fine location.
        sdkInt >= 31 -> listOf(
            BLUETOOTH_ADVERTISE,
            BLUETOOTH_CONNECT,
            BLUETOOTH_SCAN,
            FINE_LOCATION,
        )
        // Android 11 and older: Bluetooth permissions are install-time;
        // scanning requires fine location.
        else -> listOf(FINE_LOCATION)
    }

    /** Whether the notification permission is a runtime permission. */
    fun needsNotificationPermission(sdkInt: Int): Boolean = sdkInt >= 33

    /**
     * Whether the system location switch must be on for scanning to return
     * results. From Android 13 the transport no longer depends on it.
     */
    fun needsLocationServiceEnabled(sdkInt: Int): Boolean = sdkInt < 33

    fun missing(sdkInt: Int, isGranted: (String) -> Boolean): List<String> =
        transportPermissions(sdkInt).filterNot(isGranted)
}
