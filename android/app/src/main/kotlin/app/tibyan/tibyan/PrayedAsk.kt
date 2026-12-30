package app.tibyan.tibyan

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

/**
 * The prayers marked from «نعم، صليت», kept until the app takes them
 * into «صلواتي». Plain JSON: tested on the JVM.
 */
object PrayedQueue {
    /** [queue] with [prayer] of [day] added once. */
    fun add(queue: String?, day: String, prayer: String): String {
        val a = try {
            JSONArray(queue ?: "[]")
        } catch (_: Exception) {
            JSONArray()
        }
        for (i in 0 until a.length()) {
            val o = a.optJSONObject(i) ?: continue
            if (o.optString("day") == day && o.optString("prayer") == prayer) return a.toString()
        }
        a.put(JSONObject().put("day", day).put("prayer", prayer))
        return a.toString()
    }

    /** The asks still to come at [now], from the stored list. */
    fun future(asks: String?, now: Long): List<JSONObject> {
        val a = try {
            JSONArray(asks ?: "[]")
        } catch (_: Exception) {
            JSONArray()
        }
        return (0 until a.length()).mapNotNull { a.optJSONObject(it) }.filter { it.optLong("at") > now }
    }
}

/**
 * «هل صليت؟»: five minutes after each iqama, for the prayers whose adhan or
 * reminder is on. The words come from the app, in its language.
 */
object PrayedAsk {
    private const val PREFS = "tibyan_prayed_ask"
    private const val ASKS = "asks"
    private const val QUEUE = "queue"
    private const val CHANNEL = "app.tibyan.prayed_ask"
    const val ACTION_ASK = "app.tibyan.PRAYED_ASK"
    const val ACTION_YES = "app.tibyan.PRAYED_YES"

    /** Set by the running app: «نعم، صليت» pressed while it is alive is
     *  taken into «صلواتي» at once, not on the next resume. */
    var onMarked: (() -> Unit)? = null

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun pending(ctx: Context, action: String, o: JSONObject, flags: Int = 0): PendingIntent? =
        PendingIntent.getBroadcast(
            ctx,
            o.getInt("id"),
            Intent(ctx, PrayedAskReceiver::class.java)
                .setAction("$action.${o.getInt("id")}")
                .putExtra("ask", o.toString()),
            flags or PendingIntent.FLAG_IMMUTABLE,
        )

    fun replace(ctx: Context, asks: List<Map<String, Any?>>) {
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val old = PrayedQueue.future(prefs(ctx).getString(ASKS, "[]"), 0)
        val keep = asks.mapNotNull { (it["id"] as? Number)?.toInt() }.toSet()
        val nm = ctx.getSystemService(NotificationManager::class.java)
        for (o in old) {
            pending(ctx, ACTION_ASK, o, PendingIntent.FLAG_NO_CREATE)?.let { am.cancel(it) }
            // Already shown (the prayer was marked in the app): it goes too.
            if (o.getInt("id") !in keep) nm.cancel(o.getInt("id"))
        }
        val now = JSONArray()
        for (a in asks) {
            now.put(
                JSONObject()
                    .put("id", (a["id"] as Number).toInt())
                    .put("at", (a["at"] as Number).toLong())
                    .put("day", a["day"] as? String ?: "")
                    .put("prayer", a["prayer"] as? String ?: "")
                    .put("title", a["title"] as? String ?: "")
                    .put("body", a["body"] as? String ?: "")
                    .put("yes", a["yes"] as? String ?: "")
                    .put("channel", a["channel"] as? String ?: ""),
            )
        }
        prefs(ctx).edit().putString(ASKS, now.toString()).apply()
        arm(ctx)
    }

    fun arm(ctx: Context) {
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (o in PrayedQueue.future(prefs(ctx).getString(ASKS, "[]"), System.currentTimeMillis())) {
            val pi = pending(ctx, ACTION_ASK, o, PendingIntent.FLAG_UPDATE_CURRENT) ?: continue
            try {
                if (AdhanAlarms.canExact(ctx)) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, o.getLong("at"), pi)
                } else {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, o.getLong("at"), pi)
                }
            } catch (_: SecurityException) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, o.getLong("at"), pi)
            }
        }
    }

    fun post(ctx: Context, o: JSONObject) {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (!nm.areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL,
                    o.optString("channel").ifEmpty { o.optString("title") },
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
        }
        val open = PendingIntent.getActivity(
            ctx,
            o.getInt("id"),
            Intent(ctx, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .setData(Uri.parse("tibyan://prayer/times?p=${o.optString("prayer")}"))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val yes = pending(ctx, ACTION_YES, o, PendingIntent.FLAG_UPDATE_CURRENT)
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(ctx, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(ctx)
        }
        nm.notify(
            o.getInt("id"),
            b.setSmallIcon(R.drawable.ic_stat_tibyan)
                .setContentTitle(o.optString("title"))
                .setContentText(o.optString("body"))
                .setCategory(Notification.CATEGORY_REMINDER)
                .setContentIntent(open)
                .setAutoCancel(true)
                .addAction(Notification.Action.Builder(null, o.optString("yes"), yes).build())
                .build(),
        )
    }

    /** «نعم، صليت»: kept for «صلواتي», and the notice goes. */
    fun markPrayed(ctx: Context, o: JSONObject) {
        val p = prefs(ctx)
        p.edit().putString(QUEUE, PrayedQueue.add(p.getString(QUEUE, null), o.optString("day"), o.optString("prayer"))).apply()
        ctx.getSystemService(NotificationManager::class.java).cancel(o.getInt("id"))
        onMarked?.invoke()
    }

    /** The marks made while the app was away; cleared once read. */
    fun drain(ctx: Context): String {
        val p = prefs(ctx)
        val q = p.getString(QUEUE, "[]") ?: "[]"
        p.edit().remove(QUEUE).apply()
        return q
    }
}

class PrayedAskReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        when (action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> {
                PrayedAsk.arm(context)
                return
            }
        }
        val o = try {
            JSONObject(intent.getStringExtra("ask") ?: return)
        } catch (_: Exception) {
            return
        }
        when {
            action.startsWith(PrayedAsk.ACTION_YES) -> PrayedAsk.markPrayed(context, o)
            action.startsWith(PrayedAsk.ACTION_ASK) -> PrayedAsk.post(context, o)
        }
    }
}
