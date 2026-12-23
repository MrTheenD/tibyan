package app.tibyan.tibyan

import org.json.JSONObject

/**
 * The adhan's decisions, kept free of Android so they are unit-tested:
 * how an alert sounds for what the phone is doing, which alerts already
 * fired, and how long a stop holds.
 */
object AdhanPolicy {
    /**
     * How the app hears that the sound stopped: "tone" when only the
     * fallback tone played (the muezzin's file was missing), so the scene
     * stays on screen until the reader closes it; true/false otherwise.
     */
    fun endedEvent(playing: Boolean, endedOnTone: Boolean): Any =
        if (!playing && endedOnTone) "tone" else playing

    /** How an adhan alert plays. */
    enum class Playback {
        /** The adhan as chosen (full or short, then the dua). */
        FULL,

        /** The short adhan followed by the enabled recordings. */
        SHORT,

        /** A notification with a light sound and «تشغيل الأذان». */
        NOTICE,

        /** A silent notification with «تشغيل الأذان» (during a call). */
        SILENT_NOTICE,
    }

    fun withoutPlayedSalawat(files: List<String>, cueHandled: Boolean): List<String> =
        if (cueHandled) files.filterNot { AdhanParts.isSalawat(it) }
        else files

    /** «عندما يكون الهاتف قيد الاستخدام»: the setting's values. */
    const val IN_USE_NOTIFY = "notify"
    const val IN_USE_SHORT = "short"
    const val IN_USE_FULL = "full"

    /** How long a stop keeps the same adhan from starting again. */
    const val STOP_HOLD_MS = 2 * 60 * 1000L

    /** How long a fired alert is remembered. */
    const val FIRED_KEEP_MS = 24 * 60 * 60 * 1000L

    /**
     * [inCall]: a call is active (never loud over it). [inUse]: the
     * screen is on and unlocked, or other media plays. [manual]: the
     * reader asked for it («تشغيل الأذان», a preview), always full.
     */
    fun decide(
        inCall: Boolean,
        inUse: Boolean,
        choice: String?,
        manual: Boolean = false,
    ): Playback {
        if (inCall) return Playback.SILENT_NOTICE
        if (manual || !inUse) return Playback.FULL
        return when (choice) {
            IN_USE_FULL -> Playback.FULL
            IN_USE_SHORT -> Playback.SHORT
            else -> Playback.NOTICE
        }
    }

    /**
     * Whether the adhan still sounds when audio focus was refused. From
     * Android 15 ([sdk] 35) the system's «audio hardening» refuses focus to
     * an app its alarm woke with the screen off, though nothing else plays:
     * the adhan then sounds anyway, as an alarm clock does (a call was
     * checked before). Earlier, a refusal means another app holds the
     * sound, so the adhan stays a silent notice.
     */
    fun soundsWithoutFocus(sdk: Int): Boolean = sdk >= 35

    /** How late a salawat cue may start (as in the app: later, it would run into the adhan). */
    const val QUIET_LATE_MS = 2 * 1000L

    /**
     * Whether a start comes too soon after a stop (and is not asked for).
     * Stopping the salawat ([stoppedQuiet]) holds only another salawat:
     * the adhan after it always plays on time.
     */
    fun heldByStop(
        lastStopAt: Long,
        now: Long,
        manual: Boolean,
        stoppedQuiet: Boolean = false,
        incomingQuiet: Boolean = false,
    ): Boolean =
        !manual && lastStopAt > 0 && now >= lastStopAt && now - lastStopAt < STOP_HOLD_MS &&
            (!stoppedQuiet || incomingQuiet)

    /**
     * Whether a salawat cue ([incomingQuiet]) is dropped: never over an
     * adhan that plays, and never late (it would cut into the adhan).
     * An adhan is never dropped here.
     */
    fun dropQuiet(incomingQuiet: Boolean, adhanPlaying: Boolean, scheduledAt: Long, now: Long): Boolean =
        incomingQuiet && (adhanPlaying || (scheduledAt > 0 && now - scheduledAt > QUIET_LATE_MS))

    /** The alerts that fired, by their prayer's time (ms) → when recorded. */
    class FiredLog(json: String?) {
        private val fired = mutableMapOf<Long, Long>()

        init {
            try {
                val o = JSONObject(json ?: "{}")
                for (k in o.keys()) fired[k.toLong()] = o.getLong(k)
            } catch (_: Exception) {
                // A broken record: start empty.
            }
        }

        fun has(prayerAt: Long) = fired.containsKey(prayerAt)

        /** Records [prayerAt]; false when it was already there. */
        fun record(prayerAt: Long, now: Long): Boolean {
            prune(now)
            if (fired.containsKey(prayerAt)) return false
            fired[prayerAt] = now
            return true
        }

        fun prune(now: Long) {
            fired.entries.removeAll { now - it.value > FIRED_KEEP_MS }
        }

        fun toJson(): String {
            val o = JSONObject()
            for ((k, v) in fired) o.put(k.toString(), v)
            return o.toString()
        }
    }
}
