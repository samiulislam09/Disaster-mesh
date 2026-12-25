package org.disastermesh.app.service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import org.disastermesh.app.permissions.PermissionMatrix

/**
 * Resumes mesh mode after a reboot or an app update, but only if the user
 * had left it on and the required permissions are still granted.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED && action != Intent.ACTION_MY_PACKAGE_REPLACED) {
            return
        }
        if (!MeshPrefs.isEnabled(context)) return
        val missing = PermissionMatrix.missing(Build.VERSION.SDK_INT) { permission ->
            ContextCompat.checkSelfPermission(context, permission) == PackageManager.PERMISSION_GRANTED
        }
        if (missing.isNotEmpty()) return
        MeshForegroundService.start(context)
    }
}
