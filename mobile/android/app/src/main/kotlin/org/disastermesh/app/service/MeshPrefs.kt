package org.disastermesh.app.service

import android.content.Context

/**
 * Small native mirror of "the user turned mesh mode on", readable before the
 * Flutter engine exists (boot, service restart after process death).
 */
object MeshPrefs {
    private const val FILE = "disastermesh_native"
    private const val KEY_ENABLED = "mesh_enabled"
    private const val KEY_TITLE = "notification_title"
    private const val KEY_TEXT = "notification_text"
    private const val KEY_STOP = "notification_stop"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun isEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_ENABLED, false)

    fun setEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_ENABLED, enabled).apply()
    }

    /** Last notification texts supplied by Dart, already localised. */
    fun notificationTexts(context: Context): Triple<String, String, String> {
        val p = prefs(context)
        return Triple(
            p.getString(KEY_TITLE, null) ?: "DisasterMesh",
            p.getString(KEY_TEXT, null) ?: "Mesh communication is active",
            p.getString(KEY_STOP, null) ?: "Stop",
        )
    }

    fun setNotificationTexts(context: Context, title: String, text: String, stop: String) {
        prefs(context).edit()
            .putString(KEY_TITLE, title)
            .putString(KEY_TEXT, text)
            .putString(KEY_STOP, stop)
            .apply()
    }
}
