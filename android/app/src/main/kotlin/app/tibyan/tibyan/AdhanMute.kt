package app.tibyan.tibyan

/**
 * «كتم الأذان»: a press of a volume key during the adhan, the dua or the
 * salawat toggles mute. It stays until the next press, or until the
 * adhan ends. The adhan's level is not changed by the keys any more.
 */
class AdhanMute {
    var muted = false
        private set

    /** Toggles mute and returns the new state. */
    fun toggle(): Boolean {
        muted = !muted
        return muted
    }

    fun reset() {
        muted = false
    }

    companion object {
        /** The player volume for [muted]: silent, or full. */
        fun playerVolume(muted: Boolean): Float = if (muted) 0f else 1f
    }
}
