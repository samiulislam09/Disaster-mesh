package org.disastermesh.app.service

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import org.disastermesh.app.MainActivity
import org.disastermesh.app.MeshRuntime
import org.disastermesh.app.R
import org.disastermesh.app.nearby.NearbyEvent

/**
 * Keeps the process, and with it the Flutter engine that runs the mesh
 * engine, alive while mesh mode is on. Shows the persistent notification
 * Android requires and offers a Stop action.
 *
 * Foreground service type: connectedDevice (the app maintains Bluetooth and
 * Wi-Fi links to nearby devices).
 */
class MeshForegroundService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            MeshPrefs.setEnabled(this, false)
            // Dart stops the engine and persists the setting; the transport is
            // shut down here as well in case Dart is not listening.
            MeshRuntime.peek()?.let {
                it.manager.emit(NearbyEvent.StopRequested)
                it.manager.shutdown()
            }
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }

        if (!MeshPrefs.isEnabled(this)) {
            // Restarted by the system after the user had turned mesh mode off.
            stopSelf()
            return START_NOT_STICKY
        }

        try {
            startForegroundCompat()
        } catch (e: Exception) {
            // Android refused the foreground start (for example a background
            // start that is not exempt, or a revoked permission). Mesh mode
            // resumes when the user opens the app.
            stopSelf()
            return START_NOT_STICKY
        }
        running = true
        // Creates the Flutter engine if the process was started without UI
        // (boot or restart after being killed); Dart then resumes the mesh.
        MeshRuntime.ensure(applicationContext)
        return START_STICKY
    }

    override fun onDestroy() {
        running = false
        super.onDestroy()
    }

    private fun startForegroundCompat() {
        createChannel(this)
        val type = if (Build.VERSION.SDK_INT >= 29) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
        } else {
            0
        }
        ServiceCompat.startForeground(this, NOTIFICATION_ID, buildNotification(this), type)
    }

    private fun stopForegroundCompat() {
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
    }

    companion object {
        const val ACTION_STOP = "org.disastermesh.app.action.STOP_MESH"
        private const val CHANNEL_ID = "mesh_status"
        private const val NOTIFICATION_ID = 4107

        @Volatile
        var running: Boolean = false
            private set

        /** Returns false when Android does not allow the service to start now. */
        fun start(context: Context): Boolean = try {
            ContextCompat.startForegroundService(
                context,
                Intent(context, MeshForegroundService::class.java),
            )
            true
        } catch (e: Exception) {
            false
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, MeshForegroundService::class.java))
        }

        fun updateStatus(context: Context, title: String, text: String, stopLabel: String) {
            MeshPrefs.setNotificationTexts(context, title, text, stopLabel)
            if (!running) return
            val manager = context.getSystemService(NotificationManager::class.java)
            runCatching { manager.notify(NOTIFICATION_ID, buildNotification(context)) }
        }

        private fun createChannel(context: Context) {
            val manager = context.getSystemService(NotificationManager::class.java)
            if (manager.getNotificationChannel(CHANNEL_ID) != null) return
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "Mesh status",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply { setShowBadge(false) },
            )
        }

        private fun buildNotification(context: Context): Notification {
            val (title, text, stopLabel) = MeshPrefs.notificationTexts(context)
            val immutable = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            val open = PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
                immutable,
            )
            val stop = PendingIntent.getService(
                context,
                1,
                Intent(context, MeshForegroundService::class.java).setAction(ACTION_STOP),
                immutable,
            )
            return NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_mesh)
                .setContentTitle(title)
                .setContentText(text)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setCategory(NotificationCompat.CATEGORY_SERVICE)
                .setContentIntent(open)
                .addAction(0, stopLabel, stop)
                .build()
        }
    }
}
