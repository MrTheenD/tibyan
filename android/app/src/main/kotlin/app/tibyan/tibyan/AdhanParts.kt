package app.tibyan.tibyan

/**
 * Which file of the adhan queue is the dua or the salawat (the prayer's
 * adhan is every other file). Mirrors `adhanPartKindOf` in the app.
 */
object AdhanParts {
    fun isPrayerPart(path: String): Boolean =
        java.io.File(path).name.startsWith("dua_shaarawy") || isSalawat(path)

    /**
     * Minshawi's salawat, or a clip of the «أذكار وإبتهالات» library (its
     * folder is `dhikr_…`; the library's reciters are never muezzins).
     */
    fun isSalawat(path: String): Boolean {
        val file = java.io.File(path)
        return file.name.startsWith("salawat_minshawi") ||
            (file.parentFile?.name ?: "").startsWith("dhikr_")
    }

    /**
     * [queue] with the same muezzin's usual adhan in place of his Fajr
     * recording at [index] (`fajr_full.m4a` → `full.m4a`), or null when
     * what is there is not a Fajr recording.
     */
    fun withUsualAdhan(queue: List<String>, index: Int): List<String>? {
        val file = java.io.File(queue.getOrNull(index) ?: return null)
        if (!file.name.startsWith(FAJR)) return null
        val usual = java.io.File(file.parentFile, file.name.removePrefix(FAJR)).path
        return queue.toMutableList().also { it[index] = usual }
    }

    private const val FAJR = "fajr_"
}
