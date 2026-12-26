// Sukoon UI v21 — Android media session + rich notifications template.
// v21: queue metadata (setQueue/setQueueTitle), playback speed,
// shuffle/repeat state + onSetShuffleMode/onSetRepeatMode commands.
// Rich notifications proper now live in SukoonRichNotifications.kt.
//
// COPY-IN TEMPLATE (not compiled in this repo): drop this file into
// your app's Android source, register the service + permissions in
// AndroidManifest.xml (see docs/MEDIA_NOTIFICATIONS.md), and wire
// the MethodChannels 'sukoon/media_session' and
// 'sukoon/rich_notifications' in MainActivity to these functions.
//
// What it gives you: a foreground MediaStyle notification with
// square album art, title/artist, play/pause/next/previous +
// favorite actions and seek progress — the spectacular iPhone-like
// background-playback card Android allows. Plus rich notifications:
// BigPicture, BigText, progress, MessagingStyle, CallStyle.
//
// Honest limit: Android owns the shade/lock-screen surfaces; apps
// cannot fully restyle them. This maximises the platform APIs.
package com.sukoon.template

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Person
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build

object SukoonMediaNotifications {
    private const val CHANNEL_MEDIA = "sukoon_media"
    private const val CHANNEL_DEFAULT = "sukoon_default"
    private const val NOTIF_MEDIA = 2001
    private const val GOLD = 0xFFC9A86A.toInt()
    private const val SAGE = 0xFF3E5C48.toInt()

    private var session: MediaSession? = null

    private fun ensureChannels(context: Context) {
        val nm = context.getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(
            NotificationChannel(CHANNEL_MEDIA, "تشغيل الموسيقى",
                NotificationManager.IMPORTANCE_LOW).apply {
                description = "بطاقة الأغنية أثناء التشغيل في الخلفية"
                setShowBadge(false)
            })
        nm.createNotificationChannel(
            NotificationChannel(CHANNEL_DEFAULT, "إشعارات سكون",
                NotificationManager.IMPORTANCE_DEFAULT).apply {
                description = "إشعارات التطبيق"
            })
    }

    private fun actionIntent(context: Context, action: String, code: Int): PendingIntent {
        val intent = Intent(context, SukoonMediaReceiver::class.java)
            .setAction("com.sukoon.MEDIA_$action")
        return PendingIntent.getBroadcast(
            context, code, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    /**
     * Show/update the media card. Call from your foreground service
     * with startForeground(NOTIF_MEDIA, notification).
     */
    fun mediaNotification(
        context: Context,
        title: String,
        artist: String,
        album: String?,
        artBytes: ByteArray?,
        positionMs: Long,
        durationMs: Long,
        isPlaying: Boolean,
        isFavorite: Boolean,
        smallIconRes: Int,
        contentIntent: PendingIntent?,
        onCommand: (String) -> Unit,
        onSeek: (Long) -> Unit,
        // v21 (Dart SukoonMediaSession.update payload):
        queueTitle: String? = null,
        queueItems: List<Map<String, Any?>> = emptyList(),
        queueIndex: Int = 0,
        playbackSpeed: Float = 1f,
        shuffle: Boolean = false,
        repeatMode: String = "off", // off | all | one
    ): Notification {
        ensureChannels(context)
        val art: Bitmap? = artBytes?.let {
            BitmapFactory.decodeByteArray(it, 0, it.size)
        }
        val mediaSession = session ?: MediaSession(context, "SukoonMedia").also { s ->
            s.setCallback(object : MediaSession.Callback() {
                override fun onPlay() = onCommand("play")
                override fun onPause() = onCommand("pause")
                override fun onSkipToNext() = onCommand("next")
                override fun onSkipToPrevious() = onCommand("previous")
                override fun onStop() = onCommand("stop")
                override fun onSeekTo(pos: Long) = onSeek(pos)
                override fun onCustomAction(action: String?, extras: android.os.Bundle?) {
                    if (action == "favorite") onCommand("favorite")
                }
                // v21: system shuffle/repeat toggles -> Dart commands
                // SukoonMediaCommand.shuffle / .repeat. The app flips
                // its state and calls update() again to publish it.
                override fun onSetShuffleMode(shuffleMode: Int) =
                    onCommand("shuffle")
                override fun onSetRepeatMode(repeatMode: Int) =
                    onCommand("repeat")
            })
            session = s
        }
        mediaSession.setMetadata(
            MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, title)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, artist)
                .putString(MediaMetadata.METADATA_KEY_ALBUM, album ?: "")
                .putLong(MediaMetadata.METADATA_KEY_DURATION, durationMs)
                .apply { if (art != null) putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, art) }
                .build())
        mediaSession.setPlaybackState(
            PlaybackState.Builder()
                .setState(
                    if (isPlaying) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED,
                    positionMs, if (isPlaying) playbackSpeed else 0f)
                .setActions(
                    PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
                    PlaybackState.ACTION_SKIP_TO_NEXT or
                    PlaybackState.ACTION_SKIP_TO_PREVIOUS or
                    PlaybackState.ACTION_SEEK_TO or PlaybackState.ACTION_STOP or
                    PlaybackState.ACTION_SET_SHUFFLE_MODE or
                    PlaybackState.ACTION_SET_REPEAT_MODE)
                .setActiveQueueItemId(queueIndex.toLong())
                .addCustomAction(
                    PlaybackState.CustomAction.Builder(
                        "favorite",
                        if (isFavorite) "إزالة من المفضلة" else "أضف للمفضلة",
                        android.R.drawable.btn_star_big_on).build())
                .build())
        // v21 queue + shuffle/repeat state. Queue items let system
        // surfaces (Android Auto, Wear, some OEM shades) show what is
        // up next; the phone shade itself mostly shows the card.
        if (queueItems.isNotEmpty()) {
            mediaSession.setQueueTitle(queueTitle ?: "قائمة التشغيل")
            mediaSession.setQueue(queueItems.mapIndexed { index, item ->
                val description = android.media.MediaDescription.Builder()
                    .setMediaId(item["id"] as? String ?: index.toString())
                    .setTitle(item["title"] as? String ?: "")
                    .setSubtitle(item["artist"] as? String ?: "")
                    .build()
                android.media.session.MediaSession.QueueItem(
                    description, index.toLong())
            })
        }
        mediaSession.setShuffleMode(
            if (shuffle) PlaybackState.SHUFFLE_MODE_ALL
            else PlaybackState.SHUFFLE_MODE_NONE)
        mediaSession.setRepeatMode(
            when (repeatMode) {
                "one" -> PlaybackState.REPEAT_MODE_ONE
                "all" -> PlaybackState.REPEAT_MODE_ALL
                else -> PlaybackState.REPEAT_MODE_NONE
            })
        mediaSession.isActive = true

        return Notification.Builder(context, CHANNEL_MEDIA)
            .setSmallIcon(smallIconRes)
            .setContentTitle(title)
            .setContentText(artist)
            .setSubText(album ?: "سكون ميوزك")
            .setLargeIcon(art)
            .setColor(GOLD)
            .setContentIntent(contentIntent)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOnlyAlertOnce(true)
            .setOngoing(isPlaying)
            .addAction(Notification.Action.Builder(
                android.R.drawable.ic_media_previous, "السابق",
                actionIntent(context, "previous", 1)).build())
            .addAction(Notification.Action.Builder(
                if (isPlaying) android.R.drawable.ic_media_pause
                else android.R.drawable.ic_media_play,
                if (isPlaying) "إيقاف مؤقت" else "تشغيل",
                actionIntent(context, if (isPlaying) "pause" else "play", 2)).build())
            .addAction(Notification.Action.Builder(
                android.R.drawable.ic_media_next, "التالي",
                actionIntent(context, "next", 3)).build())
            .setStyle(
                Notification.MediaStyle()
                    .setMediaSession(mediaSession.sessionToken)
                    .setShowActionsInCompactView(0, 1, 2))
            .build()
    }

    fun stopMedia(context: Context) {
        session?.isActive = false
        session?.release()
        session = null
        context.getSystemService(NotificationManager::class.java)
            .cancel(NOTIF_MEDIA)
    }

    /** Rich notification: kind = bigPicture|bigText|progress|messaging|call. */
    fun richNotification(
        context: Context,
        id: Int,
        kind: String,
        title: String,
        body: String,
        channelId: String,
        channelName: String,
        bigPicture: Bitmap?,
        progress: Double?,
        actions: List<String>,
        smallIconRes: Int,
        contentIntent: PendingIntent?,
    ) {
        ensureChannels(context)
        val nm = context.getSystemService(NotificationManager::class.java)
        if (nm.getNotificationChannel(channelId) == null) {
            nm.createNotificationChannel(
                NotificationChannel(channelId, channelName,
                    NotificationManager.IMPORTANCE_DEFAULT))
        }
        val builder = Notification.Builder(context, channelId)
            .setSmallIcon(smallIconRes)
            .setContentTitle(title)
            .setContentText(body)
            .setColor(SAGE)
            .setContentIntent(contentIntent)
            .setAutoCancel(true)
        when (kind) {
            "bigPicture" -> if (bigPicture != null) {
                builder.setLargeIcon(bigPicture)
                    .setStyle(Notification.BigPictureStyle()
                        .bigPicture(bigPicture)
                        .bigLargeIcon(null as Bitmap?)
                        .setSummaryText(body))
            }
            "bigText" -> builder.setStyle(
                Notification.BigTextStyle().bigText(body))
            "progress" -> {
                val pct = ((progress ?: 0.0) * 100).toInt().coerceIn(0, 100)
                builder.setProgress(100, pct, progress == null)
                    .setSubText("$pct٪")
            }
            "messaging" -> {
                val sender = Person.Builder().setName(title).build()
                builder.setStyle(
                    Notification.MessagingStyle(
                        Person.Builder().setName("أنت").build())
                        .addMessage(body, System.currentTimeMillis(), sender))
            }
            "call" -> {
                if (Build.VERSION.SDK_INT >= 31) {
                    val caller = Person.Builder().setName(title)
                        .setImportant(true).build()
                    builder.setCategory(Notification.CATEGORY_CALL)
                        .setStyle(Notification.CallStyle.forIncomingCall(
                            caller,
                            actionIntent(context, "decline", 10),
                            actionIntent(context, "answer", 11)))
                }
            }
        }
        actions.forEachIndexed { i, label ->
            builder.addAction(Notification.Action.Builder(
                null, label, actionIntent(context, "action_$i", 20 + i)).build())
        }
        nm.notify(id, builder.build())
    }
}

/** Receives media/rich action broadcasts; forward to Flutter channel. */
class SukoonMediaReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Wire: send intent.action suffix to the 'sukoon/media_session'
        // MethodChannel as invokeMethod("command", name).
    }
}
