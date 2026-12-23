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
}
