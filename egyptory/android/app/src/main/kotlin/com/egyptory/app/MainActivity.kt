package com.egyptory.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createTripUpdatesChannel()
    }

    /**
     * High-importance channel for trip pushes (plan changes, votes, join
     * requests), so they pop up on screen when the app is in the background.
     * FCM's fallback "Miscellaneous" channel only shows them in the tray.
     * The id matches the manifest's default channel and the Cloud Functions
     * (functions/src/notify.ts). Creating an existing channel is a no-op.
     */
    private fun createTripUpdatesChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            TRIP_UPDATES_CHANNEL,
            "Trip updates",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Plan changes, votes and join requests from your trips"
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    companion object {
        const val TRIP_UPDATES_CHANNEL = "trip_updates"
    }
}
