// Sukoon UI v21 — Android rich notifications template: channels,
// badge, RemoteViews glass/petal layouts, RemoteInput inline reply,
// progress, group summaries. (Incoming calls: SukoonCallNotification.kt;
// media session: SukoonMediaSessionService.kt.)
//
// COPY-IN TEMPLATE (not compiled in this repo — no Gradle toolchain in
// the build environment): drop this file into your app's Android
// source, fix the package, copy native_templates/res/ into your
// res/, register SukoonNotificationActionReceiver in the manifest,
// and wire the 'sukoon/rich_notifications' MethodChannel in
// MainActivity to SukoonRichNotifications.dispatch(...) — full steps
// in native_templates/README.md.
//
// Honest limits: Android owns the shade. RemoteViews gives you a
// custom slab inside the notification, but the header row, action
// buttons, reply field, background dimming and expansion behaviour
// stay the system's; there is no blur/refraction in RemoteViews.
// Badge counts have no universal Android API either (see setBadgeCount).
package com.sukoon.template

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.RemoteInput
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews

object SukoonRichNotifications {
    private const val GOLD = 0xFFC9A86A.toInt()
    private const val SAGE = 0xFF3E5C48.toInt()
    const val KEY_REPLY = "sukoon_reply_text"
    const val ACTION_TAPPED = "com.sukoon.NOTIFICATION_ACTION"
    private const val PREFS = "sukoon_notifications"
    private const val PREF_BADGE = "badge_count"

    /** Set from MainActivity: forwards action taps / replies to Flutter
     *  as invokeMethod("action", mapOf(...)) on 'sukoon/rich_notifications'.
     *  If the process was killed, the receiver still runs but this
     *  callback is null — the event is persisted (see receiver) so the
     *  app can drain it on next launch, or wire a background engine. */
    var onAction: ((notificationId: Int, actionId: String,
                    replyText: String?, payload: String?) -> Unit)? = null

    /** Small monochrome icon (Sukoon seed) from your res/drawable. */
    var smallIconRes: Int = android.R.drawable.ic_dialog_info

    private fun nm(context: Context): NotificationManager =
        context.getSystemService(NotificationManager::class.java)

    private fun resId(context: Context, type: String, name: String): Int =
        context.resources.getIdentifier(name, type, context.packageName)

    // ------------------------------------------------------------------
    // Channels (Dart: createChannel / createChannels / listChannels /
    // deleteChannel). After first creation the user owns importance,
    // sound and vibration in system settings; re-creating only updates
    // name/description — pick values deliberately the first time.
    // ------------------------------------------------------------------
    fun createChannel(context: Context, spec: Map<String, Any?>) {
        val id = spec["id"] as? String ?: return
        val channel = NotificationChannel(
            id,
            spec["name"] as? String ?: id,
            (spec["importance"] as? Number)?.toInt()
                ?: NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = spec["description"] as? String
            (spec["soundUri"] as? String)?.let { uri ->
                setSound(
                    Uri.parse(uri),
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
            }
            val vibrate = spec["enableVibration"] as? Boolean ?: true
            enableVibration(vibrate)
            @Suppress("UNCHECKED_CAST")
            (spec["vibrationPattern"] as? List<Number>)?.let { pattern ->
                if (vibrate) vibrationPattern =
                    pattern.map { it.toLong() }.toLongArray()
            }
            setShowBadge(spec["showBadge"] as? Boolean ?: true)
            val lights = spec["enableLights"] as? Boolean ?: false
            enableLights(lights)
            if (lights) lightColor =
                (spec["lightColor"] as? Number)?.toInt() ?: GOLD
            if (Build.VERSION.SDK_INT >= 29) {
                setBypassDnd(spec["bypassDnd"] as? Boolean ?: false)
            }
            group = spec["groupId"] as? String
        }
        nm(context).createNotificationChannel(channel)
    }

    fun listChannels(context: Context): List<Map<String, Any?>> =
        nm(context).notificationChannels.map { ch ->
            mapOf(
                "id" to ch.id,
                "name" to ch.name?.toString(),
                "description" to ch.description,
                "importance" to ch.importance,
                "soundUri" to ch.sound?.toString(),
                "enableVibration" to ch.shouldVibrate(),
                "vibrationPattern" to ch.vibrationPattern?.toList(),
                "showBadge" to ch.canShowBadge(),
                "enableLights" to ch.shouldShowLights(),
                "lightColor" to ch.lightColor,
                "bypassDnd" to (Build.VERSION.SDK_INT >= 29 && ch.canBypassDnd()),
                "groupId" to ch.group,
            )
        }

    fun deleteChannel(context: Context, channelId: String) =
        nm(context).deleteNotificationChannel(channelId)

    // ------------------------------------------------------------------
    // Badge. Android has no universal badge-count API: launchers show
    // a dot/count from active notifications on badge-enabled channels,
    // and Notification.setNumber feeds launchers that read it. We
    // store the count, expose it for badgeCount(), and stamp it via
    // applyBadge() on notifications you post. iOS is the platform
    // with a true app-icon badge number.
    // ------------------------------------------------------------------
    fun setBadgeCount(context: Context, count: Int) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putInt(PREF_BADGE, count.coerceAtLeast(0)).apply()
    }

    fun badgeCount(context: Context): Int =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getInt(PREF_BADGE, 0)

    fun applyBadge(context: Context, builder: Notification.Builder) {
        val count = badgeCount(context)
        if (count > 0) builder.setNumber(count)
    }

    // ------------------------------------------------------------------
    // Actions, incl. RemoteInput inline reply. The PendingIntent MUST
    // be mutable or the system cannot fill in the typed reply.
    // ------------------------------------------------------------------
    private fun actionPendingIntent(
        context: Context, notificationId: Int, actionId: String,
        payload: String?,
    ): PendingIntent {
        val intent = Intent(context, SukoonNotificationActionReceiver::class.java)
            .setAction(ACTION_TAPPED)
            .putExtra("notificationId", notificationId)
            .putExtra("actionId", actionId)
            .putExtra("payload", payload)
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
        return PendingIntent.getBroadcast(
            context, notificationId * 31 + actionId.hashCode(), intent, flags)
    }

    @Suppress("UNCHECKED_CAST")
    private fun addActions(
        context: Context, builder: Notification.Builder, notificationId: Int,
        richActions: List<Map<String, Any?>>, payload: String?,
    ) {
        for (action in richActions) {
            val actionId = action["id"] as? String ?: continue
            val label = action["label"] as? String ?: actionId
            val iconRes = (action["iconName"] as? String)
                ?.let { resId(context, "drawable", it) }?.takeIf { it != 0 }
            val actionBuilder = Notification.Action.Builder(
                iconRes?.let {
                    android.graphics.drawable.Icon.createWithResource(context, it)
                },
                label,
                actionPendingIntent(context, notificationId, actionId, payload),
            )
            if (action["replyInput"] as? Boolean == true) {
                actionBuilder.addRemoteInput(
                    RemoteInput.Builder(KEY_REPLY)
                        .setLabel(action["replyHint"] as? String ?: "اكتب ردّك…")
                        .build())
                // Keep the notification up until the reply is sent.
                actionBuilder.setAllowGeneratedReplies(false)
            }
            builder.addAction(actionBuilder.build())
        }
    }

    // ------------------------------------------------------------------
    // RemoteViews glass/petal slab (res/layout/sukoon_notification_*).
    // Falls back to a plain notification if the layouts were not copied.
    // ------------------------------------------------------------------
    fun remoteViewsNotification(
        context: Context,
        id: Int,
        title: String,
        body: String,
        subtitle: String?,
        channelId: String,
        art: Bitmap?,
        progress: Double?,
        badge: Int?,
        richActions: List<Map<String, Any?>>,
        groupKey: String?,
        payload: String?,
        contentIntent: PendingIntent?,
    ) {
        val collapsedId = resId(context, "layout", "sukoon_notification_collapsed")
        val expandedId = resId(context, "layout", "sukoon_notification_expanded")
        val builder = Notification.Builder(context, channelId)
            .setSmallIcon(smallIconRes)
            .setContentTitle(title)
            .setContentText(body)
            .setColor(SAGE)
            .setAutoCancel(true)
            .setContentIntent(contentIntent)
        if (groupKey != null) builder.setGroup(groupKey)
        applyBadge(context, builder)
        addActions(context, builder, id, richActions, payload)

        if (collapsedId != 0 && expandedId != 0) {
            fun fill(layoutId: Int, expanded: Boolean): RemoteViews {
                val views = RemoteViews(context.packageName, layoutId)
                views.setTextViewText(resId(context, "id", "sukoon_title"), title)
                views.setTextViewText(resId(context, "id", "sukoon_body"), body)
                if (art != null) {
                    views.setImageViewBitmap(
                        resId(context, "id", "sukoon_art"), art)
                }
                if (expanded) {
                    views.setTextViewText(
                        resId(context, "id", "sukoon_subtitle"),
                        subtitle ?: "سكون")
                    val row = resId(context, "id", "sukoon_progress_row")
                    if (progress != null) {
                        val pct = (progress * 100).toInt().coerceIn(0, 100)
                        views.setViewVisibility(row, View.VISIBLE)
                        views.setProgressBar(
                            resId(context, "id", "sukoon_progress"),
                            100, pct, false)
                        views.setTextViewText(
                            resId(context, "id", "sukoon_percent"), "$pct٪")
                    } else {
                        views.setViewVisibility(row, View.GONE)
                    }
                } else if (badge != null && badge > 0) {
                    val badgeId = resId(context, "id", "sukoon_badge")
                    views.setViewVisibility(badgeId, View.VISIBLE)
                    views.setTextViewText(badgeId, badge.toString())
                }
                return views
            }
            builder
                .setCustomContentView(fill(collapsedId, expanded = false))
                .setCustomBigContentView(fill(expandedId, expanded = true))
                // Decorated style: Android keeps its header + action
                // buttons around our slab (the honest maximum).
                .setStyle(Notification.DecoratedCustomViewStyle())
        } else if (progress != null) {
            val pct = (progress * 100).toInt().coerceIn(0, 100)
            builder.setProgress(100, pct, false).setSubText("$pct٪")
        }
        nm(context).notify(id, builder.build())
    }

    // ------------------------------------------------------------------
    // Progress (Dart: showProgress / updateProgress / cancelProgress).
    // Re-notify the same id to update; onlyAlertOnce avoids buzzing
    // on every percent. Throttle updates (~1/sec) — the shade and
    // Android's rate limiter dislike faster churn.
    // ------------------------------------------------------------------
    fun showProgress(
        context: Context, id: Int, title: String, body: String,
        progress: Double?, channelId: String, ongoing: Boolean,
        richActions: List<Map<String, Any?>>, payload: String?,
    ) {
        val builder = Notification.Builder(context, channelId)
            .setSmallIcon(smallIconRes)
            .setContentTitle(title)
            .setContentText(body)
            .setColor(GOLD)
            .setOngoing(ongoing)
            .setOnlyAlertOnce(true)
            .setAutoCancel(!ongoing)
        if (progress == null) {
            builder.setProgress(0, 0, true)
        } else {
            val pct = (progress * 100).toInt().coerceIn(0, 100)
            builder.setProgress(100, pct, false).setSubText("$pct٪")
        }
        addActions(context, builder, id, richActions, payload)
        nm(context).notify(id, builder.build())
    }

    // ------------------------------------------------------------------
    // Group summary (Dart: showGroupSummary; children via show with
    // the same groupKey). Android 7+ auto-groups 4+ notifications,
    // but an explicit summary controls the collapsed text.
    // ------------------------------------------------------------------
    fun showGroupSummary(
        context: Context, id: Int, groupKey: String, title: String,
        body: String, summaryText: String?, channelId: String,
    ) {
        val builder = Notification.Builder(context, channelId)
            .setSmallIcon(smallIconRes)
            .setContentTitle(title)
            .setContentText(body)
            .setColor(SAGE)
            .setGroup(groupKey)
            .setGroupSummary(true)
            .setAutoCancel(true)
        if (summaryText != null) {
            builder.setStyle(
                Notification.InboxStyle().setSummaryText(summaryText))
        }
        applyBadge(context, builder)
        nm(context).notify(id, builder.build())
    }

    fun cancel(context: Context, id: Int) = nm(context).cancel(id)
    fun cancelAll(context: Context) = nm(context).cancelAll()

    // ------------------------------------------------------------------
    // MethodChannel dispatch. MainActivity:
    //   MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
    //       "sukoon/rich_notifications").setMethodCallHandler { call, result ->
    //       result.success(SukoonRichNotifications.dispatch(
    //           this, call.method, call.arguments, contentIntent()))
    //   }
    // Returns true/false for bool methods, a list for listChannels,
    // an Int for badgeCount, null for unknown methods.
    // ------------------------------------------------------------------
    @Suppress("UNCHECKED_CAST")
    fun dispatch(
        context: Context, method: String, arguments: Any?,
        contentIntent: PendingIntent? = null,
    ): Any? {
        val args = arguments as? Map<String, Any?> ?: emptyMap()
        return when (method) {
            "createChannel" -> { createChannel(context, args); true }
            "createChannels" -> {
                (arguments as? List<Map<String, Any?>>)
                    ?.forEach { createChannel(context, it) }
                true
            }
            "listChannels" -> listChannels(context)
            "deleteChannel" -> {
                (arguments as? String)?.let { deleteChannel(context, it) }; true
            }
            "setBadgeCount" -> {
                setBadgeCount(context, (arguments as? Number)?.toInt() ?: 0); true
            }
            "clearBadgeCount" -> { setBadgeCount(context, 0); true }
            "badgeCount" -> badgeCount(context)
            "show" -> {
                remoteViewsNotification(
                    context,
                    id = (args["id"] as? Number)?.toInt() ?: 0,
                    title = args["title"] as? String ?: "",
                    body = args["body"] as? String ?: "",
                    subtitle = args["channelName"] as? String,
                    channelId = args["channelId"] as? String ?: "sukoon_default",
                    art = null, // decode bigPictureUrl in your app if needed
                    progress = (args["progress"] as? Number)?.toDouble(),
                    badge = badgeCount(context),
                    richActions = args["richActions"]
                        as? List<Map<String, Any?>> ?: emptyList(),
                    groupKey = args["groupKey"] as? String,
                    payload = args["payload"] as? String,
                    contentIntent = contentIntent,
                )
                true
            }
            "showProgress" -> {
                showProgress(
                    context,
                    id = (args["id"] as? Number)?.toInt() ?: 0,
                    title = args["title"] as? String ?: "",
                    body = args["body"] as? String ?: "",
                    progress = (args["progress"] as? Number)?.toDouble(),
                    channelId = args["channelId"] as? String
                        ?: "sukoon_downloads",
                    ongoing = args["ongoing"] as? Boolean ?: true,
                    richActions = args["richActions"]
                        as? List<Map<String, Any?>> ?: emptyList(),
                    payload = args["payload"] as? String,
                )
                true
            }
            "showGroupSummary" -> {
                showGroupSummary(
                    context,
                    id = (args["id"] as? Number)?.toInt() ?: 0,
                    groupKey = args["groupKey"] as? String ?: "sukoon",
                    title = args["title"] as? String ?: "",
                    body = args["body"] as? String ?: "",
                    summaryText = args["summaryText"] as? String,
                    channelId = args["channelId"] as? String
                        ?: "sukoon_default",
                )
                true
            }
            "showIncomingCall" -> SukoonCallNotification.show(context, args)
            "cancel" -> {
                cancel(context, (arguments as? Number)?.toInt() ?: 0); true
            }
            "cancelAll" -> { cancelAll(context); true }
            else -> null
        }
    }
}

/** Receives action taps + RemoteInput replies. Register in the
 *  manifest (exported=false). Forwards to Flutter via
 *  [SukoonRichNotifications.onAction]; persists the last event so a
 *  cold-started app can drain it. A reply should also update/cancel
 *  the notification (Android shows a spinner until you do) — the
 *  Dart side typically re-posts or cancels on the reply event. */
class SukoonNotificationActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val notificationId = intent.getIntExtra("notificationId", 0)
        val actionId = intent.getStringExtra("actionId") ?: return
        val payload = intent.getStringExtra("payload")
        val replyText = RemoteInput.getResultsFromIntent(intent)
            ?.getCharSequence(SukoonRichNotifications.KEY_REPLY)?.toString()

        context.getSharedPreferences("sukoon_notifications", Context.MODE_PRIVATE)
            .edit()
            .putInt("last_action_id", notificationId)
            .putString("last_action", actionId)
            .putString("last_reply", replyText)
            .putString("last_payload", payload)
            .apply()

        SukoonRichNotifications.onAction
            ?.invoke(notificationId, actionId, replyText, payload)
    }
}
