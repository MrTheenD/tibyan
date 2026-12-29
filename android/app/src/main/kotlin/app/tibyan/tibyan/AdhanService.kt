package app.tibyan.tibyan

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.media.VolumeProvider
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.net.Uri
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import org.json.JSONObject

/**
 * Plays the adhan (then the dua, when chosen) as a media-playback
 * foreground service: an ongoing notification with «إيقاف», and a
 * remote-volume MediaSession so a volume key toggles mute (also over the
 * lock screen) instead of changing the level. Locking the screen leaves
 * the audio queue playing.
 */
class AdhanService : Service() {
    private var player: MediaPlayer? = null
    private var session: MediaSession? = null
    private var queue: List<String> = emptyList()
    private var index = 0
    private var preview = false
    private var quiet = false
    private var salawatCueFor = 0L
    private val isBeforeCue get() = quiet && salawatCueFor > 0L
    private val mute = AdhanMute()

    /** The foreground notice of what plays now (kept when a cue is dropped). */
    private var shown: Notification? = null
    /** The notice's stop text, and the text it was built with. */
    private var shownLabel = ""
    private var noticeTitle = ""
    private var noticeBody = ""
    private var noticePayload = ""
    private var stopLabel = ""
    private var volume = AlarmVolume.DEFAULT
    private val alarmVolume by lazy {
        val am = getSystemService(AUDIO_SERVICE) as android.media.AudioManager
        AlarmVolume(object : AlarmVolume.Stream {
            override val max get() = am.getStreamMaxVolume(android.media.AudioManager.STREAM_ALARM)
            override var level: Int
                get() = am.getStreamVolume(android.media.AudioManager.STREAM_ALARM)
                set(v) {
                    try {
                        am.setStreamVolume(android.media.AudioManager.STREAM_ALARM, v, 0)
                    } catch (e: SecurityException) {
                        // Do-Not-Disturb owns the alarm stream: respected.
                        Log.w(TAG, "alarm volume not changed", e)
                    }
                }
        })
    }
    private var toneTried = false
    private var focus: AudioFocusRequest? = null
    private val focusListener = AudioManager.OnAudioFocusChangeListener { change ->
        // A call (or another app) takes the sound: the adhan ends, and
        // never comes back by itself when the focus returns.
        if (change == AudioManager.AUDIOFOCUS_LOSS ||
            change == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT
        ) {
            finish()
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            userStop()
            return START_NOT_STICKY
        }
        val alertJson = intent?.getStringExtra("alert")
        val alert = alertJson?.let {
            try {
                JSONObject(it)
            } catch (_: Exception) {
                null
            }
        }
        // «تشغيل الأذان» on the notice: the full adhan, asked for.
        val manual = intent?.action == ACTION_PLAY ||
            (intent?.getBooleanExtra("manual", false) ?: false)
        if (intent?.action == ACTION_PLAY) AdhanGate.cancelNotice(this)
        val files = if (intent?.action == ACTION_PLAY && alert != null) {
            alert.optJSONArray("files")?.let { a -> (0 until a.length()).map { a.getString(it) } }
                ?: emptyList()
        } else {
            intent?.getStringArrayListExtra("files") ?: arrayListOf()
        }
        val title = intent?.getStringExtra("title") ?: alert?.optString("title") ?: ""
        val body = intent?.getStringExtra("body") ?: alert?.optString("body") ?: ""
        val payload = intent?.getStringExtra("payload") ?: alert?.optString("payload") ?: ""
        val incomingQuiet = alert?.optBoolean("quiet", false)
            ?: intent?.getBooleanExtra("quiet", false)
            ?: false
        // A late salawat, or one that comes while an adhan plays: dropped,
        // and the adhan goes on untouched.
        if (!manual && AdhanPolicy.dropQuiet(
                incomingQuiet,
                adhanPlaying = playing && !quiet,
                scheduledAt = alert?.optLong("at", 0L) ?: 0L,
                now = System.currentTimeMillis(),
            )
        ) {
            val keep = shown
            if (playing && keep != null) {
                startForeground(NOTIFICATION_ID, keep)
                return START_NOT_STICKY
            }
            quiet = true
            startForeground(NOTIFICATION_ID, notification(title0(intent, alert), "", ""))
            finish()
            return START_NOT_STICKY
        }
        preview = intent?.getBooleanExtra("preview", false) ?: false
        quiet = incomingQuiet
        salawatCueFor = alert?.optLong("salawatCueFor") ?: 0L
        volume = if (intent?.hasExtra("volume") == true) {
            intent.getDoubleExtra("volume", AlarmVolume.DEFAULT)
        } else {
            alert?.optDouble("volume", AlarmVolume.DEFAULT) ?: AlarmVolume.DEFAULT
        }
        toneTried = false
        // In the app's language (the system's may differ).
        stopLabel = intent?.getStringExtra("stopLabel")
            ?: alert?.optString("stopLabel")?.ifEmpty { null }
            ?: inAppLanguage().getString(R.string.adhan_stop)
        noticeTitle = title
        noticeBody = body
        noticePayload = payload
        val notification = notification(title, body, payload)
        shown = notification
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        // The foreground notice is up (required); now whether to sound.
        if (!preview && !manual && AdhanGate.heldByStop(this, manual = false, quiet = quiet)) {
            // Stopped moments ago: a duplicate alarm or a re-sent start.
            finish()
            return START_NOT_STICKY
        }
        // «جرّب الأذان» behaves like the real one over a call: silent.
        if (AdhanGate.inCall(this)) {
            finish()
            if (!preview) alert?.let { AdhanGate.postNotice(this, it, silent = true) }
            return START_NOT_STICKY
        }
        if (!playing && !requestFocus() && !AdhanPolicy.soundsWithoutFocus(Build.VERSION.SDK_INT)) {
            finish()
            if (!preview) alert?.let { AdhanGate.postNotice(this, it, silent = true) }
            return START_NOT_STICKY
        }
        releasePlayer()
        // An alert with nothing on the device still sounds: the tone.
        queue = AdhanPolicy.withoutPlayedSalawat(
            files,
            cueHandled = !quiet && AdhanGate.salawatCueHandled(this, salawatCueFor),
        ).ifEmpty { listOf(TONE) }
        index = 0
        startSession(title)
        endedOnTone = false
        playing = true
        if (!isBeforeCue) onPlaying?.invoke(true)
        playCurrent()
        return START_NOT_STICKY
    }

    private fun usage(): Int =
        if (quiet) AudioAttributes.USAGE_MEDIA else AudioAttributes.USAGE_ALARM

    private fun title0(intent: Intent?, alert: JSONObject?): String =
        intent?.getStringExtra("title") ?: alert?.optString("title") ?: ""

    private fun requestFocus(): Boolean {
        val am = getSystemService(AUDIO_SERVICE) as AudioManager
        val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(usage())
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build(),
                )
                .setOnAudioFocusChangeListener(focusListener)
                .build()
            focus = req
            am.requestAudioFocus(req)
        } else {
            @Suppress("DEPRECATION")
            am.requestAudioFocus(
                focusListener,
                AudioManager.STREAM_ALARM,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT,
            )
        }
        return granted == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    private fun abandonFocus() {
        val am = getSystemService(AUDIO_SERVICE) as AudioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { am.abandonAudioFocusRequest(it) }
        } else {
            @Suppress("DEPRECATION")
            am.abandonAudioFocus(focusListener)
        }
        focus = null
    }

    /** The reader stopped it: it does not start again for a while. */
    private fun userStop() {
        if (quiet) AdhanGate.markSalawatCueHandled(this, salawatCueFor)
        AdhanGate.markStopped(this, quiet = quiet)
        finish()
    }

    private fun notification(title: String, body: String, payload: String): Notification {
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        // A quiet start (the salawat reminder) shows its ongoing notice
        // without a heads-up banner: the screen it already opened is the
        // alert, and a banner over it would cover it. The adhan (its
        // full-screen scene is the alert) keeps the high channel.
        val channel = if (quiet) QUIET_CHANNEL else CHANNEL
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(
                channel,
                inAppLanguage().getString(
                    if (quiet) R.string.adhan_quiet_channel_name else R.string.adhan_channel_name,
                ),
                if (quiet) NotificationManager.IMPORTANCE_LOW else NotificationManager.IMPORTANCE_HIGH,
            )
            // The adhan itself is the sound.
            ch.setSound(null, null)
            // Nothing pops over the app's own alert screen.
            ch.setShowBadge(false)
            if (quiet) ch.lockscreenVisibility = Notification.VISIBILITY_SECRET
            nm.createNotificationChannel(ch)
        }
        val open = Intent(this, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (payload.isNotEmpty()) open.data = Uri.parse(payload)
        val content = PendingIntent.getActivity(
            this,
            0,
            open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val stop = PendingIntent.getService(
            this,
            1,
            Intent(this, AdhanService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, channel)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(
                if (quiet) Notification.PRIORITY_LOW else Notification.PRIORITY_HIGH,
            )
        }
        // The full-screen adhan build only: the app's own (Flutter)
        // full-screen adhan, shown over the lock screen.
        if (!quiet && fullScreenAllowed(nm)) {
            val lock = Intent(this, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .putExtra(MainActivity.EXTRA_LOCK_SCREEN, true)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            if (payload.isNotEmpty()) lock.data = Uri.parse(payload)
            val full = PendingIntent.getActivity(
                this,
                2,
                lock,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            b.setFullScreenIntent(full, true)
        }
        return b.setSmallIcon(R.drawable.ic_stat_tibyan)
            .setContentTitle(title)
            .setContentText(body)
            .setColor(0xFF0F6660.toInt())
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            // Re-posted as the parts change (the stop text): never a
            // second banner or vibration over the screen already showing.
            .setOnlyAlertOnce(true)
            .setContentIntent(content)
            .setDeleteIntent(stop)
            .addAction(
                Notification.Action.Builder(
                    null,
                    stopText().also { shownLabel = it },
                    stop,
                ).build(),
            )
            .build()
    }

    /**
     * «إيقاف» alone for the dua and the salawat (the whole queue still
     * stops); «إيقاف الأذان» for the adhan.
     */
    private fun stopText(): String =
        // A quiet start is always a salawat (its reminder or the cue
        // before the adhan): «إيقاف» from the first notice, before any
        // file has started.
        if (quiet || currentSource?.let { AdhanParts.isPrayerPart(it) } == true) {
            inAppLanguage().getString(R.string.adhan_stop_short)
        } else {
            stopLabel
        }

    /** Re-posts the notice when the part changes its stop text. */
    private fun refreshNotice() {
        if (stopText() == shownLabel) return
        val n = notification(noticeTitle, noticeBody, noticePayload)
        shown = n
        (getSystemService(NOTIFICATION_SERVICE) as NotificationManager)
            .notify(NOTIFICATION_ID, n)
    }

    /**
     * Toggles mute while the queue plays: from a volume key (the app or the
     * lock screen) or from the app's own button. One press, one toggle; the
     * app hears the new state through [onMuted].
     */
    private fun toggleMute() {
        if (!playing) return
        val muted = mute.toggle()
        val v = AdhanMute.playerVolume(muted)
        player?.setVolume(v, v)
        onMuted?.invoke(muted)
    }

    private fun fullScreenAllowed(nm: NotificationManager): Boolean = fullScreenAllowed(this, nm)

    private fun startSession(title: String) {
        session?.release()
        session = MediaSession(this, "TibyanAdhan").apply {
            // Remote volume: the volume keys come here (with the screen
            // locked or another app in front) and toggle mute; the level
            // itself is no longer changed by them.
            setPlaybackToRemote(
                object : VolumeProvider(VolumeProvider.VOLUME_CONTROL_RELATIVE, 100, 50) {
                    override fun onAdjustVolume(direction: Int) {
                        if (direction != 0) toggleMute()
                    }
                },
            )
            setPlaybackState(
                PlaybackState.Builder()
                    .setActions(PlaybackState.ACTION_STOP)
                    .setState(PlaybackState.STATE_PLAYING, 0, 1f)
                    .build(),
            )
            setCallback(object : MediaSession.Callback() {
                // Headset or media buttons stop it; the volume keys only
                // change the volume (the system does that for the session).
                override fun onStop() = userStop()
                override fun onPause() = userStop()
            })
            isActive = true
        }
        session?.setMetadata(
            android.media.MediaMetadata.Builder()
                .putString(android.media.MediaMetadata.METADATA_KEY_TITLE, title)
                .build(),
        )
    }

    private fun playCurrent() {
        val src = queue.getOrNull(index) ?: return finish()
        if (src == TONE) return playTone()
        // Alerts play downloaded files only; a link (or a missing file)
        // falls back to the tone. The library's preview may stream.
        val remote = src.startsWith("http://") || src.startsWith("https://")
        if ((remote && !preview) || (!remote && !java.io.File(src).isFile)) {
            Log.w(TAG, "adhan source not playable: $src")
            return onFileFailed(isTone = false)
        }
        start(src, isTone = false)
    }

    private fun playTone() {
        if (toneTried) return finish()
        toneTried = true
        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            ?: return finish()
        queue = listOf(TONE)
        index = 0
        start(uri.toString(), isTone = true)
    }

    private fun start(src: String, isTone: Boolean) {
        releasePlayer()
        if (!isTone) {
            currentSource = src
            onPart?.invoke(src)
        } else {
            currentSource = null
        }
        refreshNotice()
        try {
            val p = MediaPlayer()
            player = p
            p.setWakeMode(this, PowerManager.PARTIAL_WAKE_LOCK)
            p.setAudioAttributes(
                AudioAttributes.Builder()
                    // The adhan: the alarm stream, heard with the ringer or
                    // media muted. The salawat (quiet): media, so the volume
                    // keys reach its session with the screen off too (the
                    // system sends them only while media plays).
                    .setUsage(usage())
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build(),
            )
            if (isTone) {
                p.setDataSource(this, Uri.parse(src))
            } else {
                // A path or (preview) an http link: never through the
                // ContentResolver.
                p.setDataSource(src)
            }
            p.setOnCompletionListener {
                if (player !== it) return@setOnCompletionListener
                if (quiet && !isTone) AdhanGate.markSalawatCueHandled(this, salawatCueFor)
                // The tone alone ended: the scene stays (the app is told).
                if (isTone) endedOnTone = true
                index++
                releasePlayer()
                if (!isTone && index < queue.size) playCurrent() else finish()
            }
            p.setOnErrorListener { current, what, extra ->
                if (player !== current) return@setOnErrorListener true
                Log.e(TAG, "adhan playback error $what/$extra: $src")
                onFileFailed(isTone)
                true
            }
            p.setOnPreparedListener {
                if (player !== it) return@setOnPreparedListener
                try {
                    // The salawat plays at the media level the reader set.
                    if (!quiet) alarmVolume.apply(volume)
                    val v = AdhanMute.playerVolume(mute.muted)
                    it.setVolume(v, v)
                    it.start()
                } catch (e: IllegalStateException) {
                    Log.e(TAG, "adhan source could not start: $src", e)
                    onFileFailed(isTone)
                }
            }
            p.prepareAsync()
        } catch (e: Exception) {
            Log.e(TAG, "adhan source failed: $src", e)
            onFileFailed(isTone)
        }
    }

    private fun onFileFailed(isTone: Boolean) {
        releasePlayer()
        val usual = if (isTone || preview) null else AdhanParts.withUsualAdhan(queue, index)
        when {
            isTone || preview || quiet -> finish()
            // The Fajr recording is gone or broken since the alert was set.
            usual != null -> {
                queue = usual
                playCurrent()
            }
            index == 0 -> playTone()
            else -> {
                index++
                playCurrent()
            }
        }
    }

    private fun releasePlayer() {
        player?.let {
            try {
                it.stop()
            } catch (_: Exception) {
            }
            it.release()
        }
        player = null
    }

    private fun finish() {
        releasePlayer()
        abandonFocus()
        alarmVolume.restore()
        currentSource = null
        session?.release()
        session = null
        // Only a sound that really played reports «stopped»: a stop sent
        // to an idle service (the library's preview stops it first) must
        // not turn the app's fresh «playing» back off.
        val was = playing
        playing = false
        mute.reset()
        if (was && !isBeforeCue) onPlaying?.invoke(false)
        onFinished?.invoke()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        playing = false
        mute.reset()
        releasePlayer()
        abandonFocus()
        alarmVolume.restore()
        session?.release()
        super.onDestroy()
    }

    companion object {
        const val CHANNEL = "app.tibyan.adhan"

        /** The salawat reminder's own ongoing notice: low, no heads-up. */
        const val QUIET_CHANNEL = "app.tibyan.adhan.quiet"
        const val NOTIFICATION_ID = 7400
        const val ACTION_STOP = "app.tibyan.ADHAN_STOP"
        const val ACTION_PLAY = "app.tibyan.ADHAN_PLAY"
        private const val TAG = "TibyanAdhan"
        private const val TONE = "tone:"

        /**
         * The full-screen adhan over the lock screen: the permission is
         * declared (every Android build) and, on Android 14+, the reader
         * allowed it (Settings › full-screen notifications).
         */
        fun fullScreenAllowed(
            ctx: Context,
            nm: NotificationManager = ctx.getSystemService(NotificationManager::class.java),
        ): Boolean {
            val declared = try {
                ctx.packageManager
                    .getPackageInfo(ctx.packageName, android.content.pm.PackageManager.GET_PERMISSIONS)
                    .requestedPermissions?.contains("android.permission.USE_FULL_SCREEN_INTENT") == true
            } catch (_: Exception) {
                false
            }
            if (!declared) return false
            return Build.VERSION.SDK_INT < 34 || nm.canUseFullScreenIntent()
        }

        /** Whether the adhan sounds now (the activity's volume keys). */
        @Volatile
        var playing = false

        @Volatile
        private var instance: AdhanService? = null

        /**
         * A volume key pressed in the app while the adhan plays: toggles
         * mute. Returns false when nothing plays (the key is then the
         * app's own).
         */
        fun toggleMuteFromKey(): Boolean {
            val s = instance ?: return false
            if (!playing) return false
            s.toggleMute()
            return true
        }

        /**
         * The app's own mute button: toggles mute like a volume key does.
         * Returns the new state, or null when nothing plays.
         */
        fun toggleMuteFromApp(): Boolean? {
            val s = instance ?: return null
            if (!playing) return null
            s.toggleMute()
            return s.mute.muted
        }

        /** Told when mute changes, by a key or the app (the reminder screen). */
        var onMuted: ((Boolean) -> Unit)? = null

        /**
         * Where the file sounding now is: [position, duration] in ms (the
         * duration is -1 when unknown), or null while nothing plays.
         */
        fun progressMs(): LongArray? {
            val p = instance?.player ?: return null
            return try {
                longArrayOf(p.currentPosition.toLong(), p.duration.toLong())
            } catch (_: IllegalStateException) {
                null
            }
        }

        /** Told when the adhan starts and stops (the app's screen). */
        var onPlaying: ((Boolean) -> Unit)? = null

        /** Told when the adhan ends (closes the full-screen adhan). */
        var onFinished: (() -> Unit)? = null

        /** The last sound was the fallback tone, played to its end. */
        @Volatile
        var endedOnTone = false

        /** The file sounding now (null while idle or on the tone). */
        @Volatile
        var currentSource: String? = null

        /** Told when each file of the queue starts (the adhan screen's texts). */
        var onPart: ((String) -> Unit)? = null

        fun start(
            ctx: Context,
            files: List<String>,
            title: String,
            body: String,
            payload: String,
            preview: Boolean = false,
            volume: Double = AlarmVolume.DEFAULT,
            stopLabel: String? = null,
            manual: Boolean = false,
            alert: JSONObject? = null,
            quiet: Boolean = false,
        ) {
            val i = Intent(ctx, AdhanService::class.java)
                .putExtra("manual", manual)
                .putExtra("alert", alert?.toString())
                .putExtra("preview", preview)
                .putExtra("volume", volume)
                .putExtra("stopLabel", stopLabel)
                .putExtra("quiet", quiet)
                .putStringArrayListExtra("files", ArrayList(files))
                .putExtra("title", title)
                .putExtra("body", body)
                .putExtra("payload", payload)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                ctx.startForegroundService(i)
            } else {
                ctx.startService(i)
            }
        }

        fun stop(ctx: Context) {
            try {
                ctx.startService(Intent(ctx, AdhanService::class.java).setAction(ACTION_STOP))
            } catch (_: Exception) {
                // Not running and the app in the background: nothing to stop.
            }
        }
    }
}
