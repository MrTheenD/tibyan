package app.tibyan.tibyan

import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import org.json.JSONObject

/**
 * «صحة تذكيرات الأذكار»: what keeps the morning / evening adhkar reminders
 * and the salawat reminder from arriving or sounding (Android). Read by the
 * app on open, on resume and from its settings row; after a reboot or an
 * update a notice is posted at once (at most one a day) if the reader has
 * a reminder on.
 */
object AdhkarHealth {
    /** «تذكير الأذكار» (flutter_local_notifications): its id, as Dart keeps it. */
    const val CHANNEL = "app.tibyan.adhkar"

    /** The checks, each true when fine. */
    data class Report(
        val notifications: Boolean,
        val channel: Boolean,
        val exact: Boolean,
        val battery: Boolean,
        val audio: Boolean,
    ) {
        fun toMap(): Map<String, Boolean> = mapOf(
            "notifications" to notifications,
            "channel" to channel,
            "exact" to exact,
            "battery" to battery,
            "audio" to audio,
        )
    }

    /** The checks that stop the reminders, in the order they are fixed. */
    fun blocking(r: Report): List<String> = buildList {
        if (!r.notifications) add("notifications")
        if (!r.channel) add("channel")
        if (!r.exact) add("exact")
        if (!r.audio) add("audio")
    }

    /**
     * Whether to post the notice: notifications must be allowed (else
     * nothing can show), something else must be broken, and none was
     * posted today.
     */
    fun shouldNotify(r: Report, lastDay: String?, today: String): Boolean =
        r.notifications && blocking(r).isNotEmpty() && lastDay != today

    /** Whether any adhkar reminder is on: nothing to warn about otherwise. */
    fun anyOn(ctx: Context): Boolean {
        val s = adhkarSettings(ctx) ?: return false
        return s.optBoolean("morningOn", false) ||
            s.optBoolean("eveningOn", false) ||
            s.optBoolean("salawatOn", false)
    }

    /** The adhkar settings (Dart keeps them in flutter's preferences). */
    fun adhkarSettings(ctx: Context): JSONObject? = try {
        val raw = flutterPrefs(ctx, "adhkar.settings.v1")
        if (raw == null) null else JSONObject(raw)
    } catch (_: Exception) {
        null
    }

    /** The chosen salawat reciter, as the prayer settings keep it. */
    fun salawatReciter(ctx: Context): String = try {
        val raw = flutterPrefs(ctx, "prayer.settings.v1")
        if (raw == null) "salawat" else {
            val id = JSONObject(raw).optString("salawatReciter", "salawat")
            if (id in SALAWAT_RECITERS) id else "salawat"
        }
    } catch (_: Exception) {
        "salawat"
    }

    /** Whether the reciter's salawat clip is on the device. */
    fun audioOnDevice(ctx: Context, reciter: String): Boolean = try {
        val folder = if (reciter.startsWith("dhikr_")) reciter else "extras"
        val file = if (reciter.startsWith("dhikr_")) "short.m4a" else "salawat_minshawi.m4a"
        java.io.File(java.io.File(ctx.filesDir, "adhan/$folder"), file).exists()
    } catch (_: Exception) {
        false
    }

    /** Flutter's preferences: keys carry the `flutter.` prefix there. */
    private fun flutterPrefs(ctx: Context, key: String): String? =
        ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.$key", null)

    private const val PREFS = "tibyan_adhkar_health"
    private const val LAST = "lastNoticeDay"
    private const val NOTICE_CHANNEL = "app.tibyan.adhkar_health"
    const val NOTICE_ID = 7802

    fun read(ctx: Context): Report {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        val notifications = nm.areNotificationsEnabled()
        val channel = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Not made yet (no reminder so far): made at default importance.
            val ch = nm.getNotificationChannel(CHANNEL)
            ch == null || ch.importance >= NotificationManager.IMPORTANCE_DEFAULT
        } else {
            true
        }
        val battery = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            ctx.getSystemService(PowerManager::class.java)
                .isIgnoringBatteryOptimizations(ctx.packageName) &&
                (Build.VERSION.SDK_INT < Build.VERSION_CODES.P ||
                    !ctx.getSystemService(android.app.ActivityManager::class.java)
                        .isBackgroundRestricted)
        } else {
            true
        }
        val s = adhkarSettings(ctx)
        val salawatOn = s?.optBoolean("salawatOn", false) == true
        val reciter = salawatReciter(ctx)
        return Report(
            notifications = notifications,
            channel = channel,
            exact = AdhanAlarms.canExact(ctx),
            battery = battery,
            audio = !salawatOn || audioOnDevice(ctx, reciter),
        )
    }

    private fun today(): String {
        val c = java.util.Calendar.getInstance()
        return "${c.get(java.util.Calendar.YEAR)}-${c.get(java.util.Calendar.DAY_OF_YEAR)}"
    }

    /** Posts «تذكيرات الأذكار تحتاج إذنًا» when [shouldNotify]; true when posted. */
    fun notifyIfDue(ctx: Context): Boolean {
        if (!anyOn(ctx)) return false
        val r = read(ctx)
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val day = today()
        if (!shouldNotify(r, prefs.getString(LAST, null), day)) return false
        val res = ctx.inAppLanguage()
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(
                    NOTICE_CHANNEL,
                    res.getString(R.string.adhkar_health_channel),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
        }
        val open = PendingIntent.getActivity(
            ctx,
            NOTICE_ID,
            Intent(ctx, MainActivity::class.java)
                .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(ctx, NOTICE_CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(ctx)
        }
        val body = res.getString(
            when (blocking(r).first()) {
                "channel" -> R.string.adhkar_health_channel_off
                "exact" -> R.string.adhkar_health_exact
                "audio" -> R.string.adhkar_health_audio
                else -> R.string.adhkar_health_notifications
            },
        )
        nm.notify(
            NOTICE_ID,
            b.setSmallIcon(R.drawable.ic_stat_tibyan)
                .setContentTitle(res.getString(R.string.adhkar_health_title))
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
        prefs.edit().putString(LAST, day).apply()
        return true
    }

    /** After a reboot or an update: only for a reader with a reminder on. */
    fun checkAfterUpdate(ctx: Context) {
        // The prayers' boot receiver wakes at the same time for the adhan;
        // a reader with prayer times off still has these alarms armed.
        if (!anyOn(ctx)) return
        try {
            notifyIfDue(ctx)
        } catch (_: Exception) {}
    }

    /** The salawat reciters Dart knows; anything else is the default. */
    private val SALAWAT_RECITERS = setOf(
        "salawat",
        "dhikr_fashni",
        "dhikr_abdulbasit",
        "dhikr_omran",
        "dhikr_naqshbandi",
        "dhikr_bahtimi",
        "dhikr_dosari",
    )

    /** Opens the «تذكير الأذكار» channel's settings (or the app's). */
    fun openChannelSettings(activity: Activity) {
        SettingsLinks.open(activity, SettingsLinks.Link.CHANNEL, CHANNEL)
    }
}
