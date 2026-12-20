package app.tibyan.tibyan

/**
 * Which file of the adhan queue is the dua or the salawat (the prayer's
 * adhan is every other file). Mirrors `adhanPartKindOf` in the app.
 */
object AdhanParts {
    fun isPrayerPart(path: String): Boolean {
        val name = java.io.File(path).name
        return name.startsWith("dua_shaarawy") || name.startsWith("salawat_minshawi")
    }
}
