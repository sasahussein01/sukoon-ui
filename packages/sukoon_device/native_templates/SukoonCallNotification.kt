// Sukoon UI v21 — Android incoming-call template: CallStyle +
// full-screen intent (Dart: SukoonRichNotifications.showIncomingCall).
//
// COPY-IN TEMPLATE (not compiled in this repo). Needs:
//   <uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>
//   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
// Android 14+ grants USE_FULL_SCREEN_INTENT automatically only to
// calling/alarm apps; other apps must send the user to the special
// app-access settings screen, and the user can revoke it. When the
// permission is missing the notification still posts as a heads-up
// CallStyle notification — it just does not take over the screen.
// A real telephony/VoIP app should also integrate Telecom/CallKit-
// style self-managed connections; this template is the notification
// surface only.
//
// Answer/decline arrive in Dart on SukoonRichNotifications.actionEvents
// as actionId "answer" / "decline" (via SukoonNotificationActionReceiver).
package com.sukoon.template

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Person
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.drawable.Icon
import android.os.Build

object SukoonCallNotification {
    private const val GOLD = 0xFFC9A86A.toInt()

    private fun actionIntent(
        context: Context, notificationId: Int, actionId: String,
        payload: String?, code: Int,
    ): PendingIntent {
        val intent = Intent(context, SukoonNotificationActionReceiver::class.java)
            .setAction(SukoonRichNotifications.ACTION_TAPPED)
            .putExtra("notificationId", notificationId)
            .putExtra("actionId", actionId)
            .putExtra("payload", payload)
        return PendingIntent.getBroadcast(
            context, code, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    /**
     * Post the incoming-call notification.
     *
     * [fullScreenIntent] should open your call screen activity
     * (showWhenLocked + turnScreenOn). When null, a content intent
     * to the launcher activity is used and full-screen is skipped.
     * [avatar] is the caller's square photo, if you have it decoded.
     */
    fun show(
        context: Context,
        args: Map<String, Any?>,
        avatar: Bitmap? = null,
        fullScreenIntent: PendingIntent? = null,
    ): Boolean {
        val id = (args["id"] as? Number)?.toInt() ?: 0
        val callerName = args["callerName"] as? String ?: "مكالمة واردة"
        val callerNumber = args["callerNumber"] as? String
        val isVideo = args["isVideo"] as? Boolean ?: false
        val fullScreen = args["fullScreen"] as? Boolean ?: true
        val channelId = args["channelId"] as? String ?: "sukoon_calls"
        val timeoutMs = (args["timeoutMs"] as? Number)?.toLong()
        val payload = args["payload"] as? String

        val decline = actionIntent(context, id, "decline", payload, 4101)
        val answer = actionIntent(context, id, "answer", payload, 4102)

        val builder = Notification.Builder(context, channelId)
            .setSmallIcon(SukoonRichNotifications.smallIconRes)
            .setContentTitle(callerName)
            .setContentText(
                callerNumber ?: if (isVideo) "مكالمة فيديو واردة"
                else "مكالمة واردة")
            .setColor(GOLD)
            .setCategory(Notification.CATEGORY_CALL)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
        if (timeoutMs != null) builder.setTimeoutAfter(timeoutMs)
        if (avatar != null) builder.setLargeIcon(avatar)

        if (Build.VERSION.SDK_INT >= 31) {
            // CallStyle: system-drawn answer/decline, caller identity,
            // verification badge support — the iPhone-like call card
            // Android allows. The layout itself is the system's.
            val caller = Person.Builder()
                .setName(callerName)
                .setImportant(true)
                .apply {
                    if (avatar != null) {
                        setIcon(Icon.createWithBitmap(avatar))
                    }
                    if (callerNumber != null) setUri("tel:$callerNumber")
                }
                .build()
            builder.setStyle(
                Notification.CallStyle.forIncomingCall(caller, decline, answer)
                    .setIsVideo(isVideo))
        } else {
            // Pre-31 fallback: plain actions with the same ids.
            builder
                .addAction(Notification.Action.Builder(
                    null, "رفض", decline).build())
                .addAction(Notification.Action.Builder(
                    null, "رد", answer).build())
        }

        if (fullScreen && fullScreenIntent != null) {
            // Takes over the lock screen like a real call. Requires
            // USE_FULL_SCREEN_INTENT (see header). High-importance
            // channel required, otherwise Android demotes it.
            builder.setFullScreenIntent(fullScreenIntent, true)
            builder.setContentIntent(fullScreenIntent)
        }

        context.getSystemService(NotificationManager::class.java)
            .notify(id, builder.build())
        return true
    }

    fun cancel(context: Context, id: Int) =
        context.getSystemService(NotificationManager::class.java).cancel(id)
}
