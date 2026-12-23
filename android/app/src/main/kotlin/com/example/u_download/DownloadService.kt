package com.example.u_download

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.IBinder

/** Keeps downloads running while the app is in the background. */
class DownloadService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Engine.start(this)
        manager().createNotificationChannel(
            NotificationChannel(CHANNEL, "Downloads", NotificationManager.IMPORTANCE_LOW)
        )
        startForeground(NOTE, note(), ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
        running = this
        if (intent?.action == PAUSE) Engine.pauseAll()
        refresh()
        return START_NOT_STICKY
    }

    /** Android 15 and later limit how long this can run. The user can resume. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        Engine.pauseAll()
        stop()
    }

    override fun onDestroy() {
        if (running === this) running = null
        super.onDestroy()
    }

    private fun manager() = getSystemService(NotificationManager::class.java)

    private fun stop() {
        running = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun note(): Notification {
        val item = Engine.current()
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
        )
        val pause = PendingIntent.getService(
            this, 1, Intent(this, DownloadService::class.java).setAction(PAUSE),
            PendingIntent.FLAG_IMMUTABLE
        )
        val percent = item?.percent?.toInt() ?: 0
        return Notification.Builder(this, CHANNEL)
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle(item?.title ?: "UDownload")
            .setContentText(if (item?.finishing == true) "Finishing" else "$percent%")
            .setProgress(100, percent, percent == 0 || item?.finishing == true)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .addAction(Notification.Action.Builder(null, "Pause", pause).build())
            .build()
    }

    companion object {
        private const val CHANNEL = "downloads"
        private const val PAUSE = "pause"
        private const val NOTE = 1
        private var running: DownloadService? = null

        /** Main thread only. */
        fun refresh() {
            val service = running ?: return
            if (Engine.hasActive()) service.manager().notify(NOTE, service.note())
            else service.stop()
        }
    }
}
