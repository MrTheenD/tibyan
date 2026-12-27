package app.tibyan.tibyan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AdhanPartsTest {
    @Test
    fun theDuaAndTheSalawatArePrayerParts() {
        assertTrue(AdhanParts.isPrayerPart("/data/files/dua_shaarawy.m4a"))
        assertTrue(AdhanParts.isPrayerPart("/data/files/salawat_minshawi.m4a"))
    }

    @Test
    fun theAdhanIsNotAPrayerPart() {
        assertFalse(AdhanParts.isPrayerPart("/data/files/adhan_minshawi.m4a"))
        assertFalse(AdhanParts.isPrayerPart("tone:"))
        assertFalse(AdhanParts.isPrayerPart("/data/files/adhan/tobar/fajr_full.m4a"))
    }

    @Test
    fun aFajrRecordingThatDoesNotPlayGivesWayToTheSameMuezzinsUsualAdhan() {
        val salawat = "/data/files/adhan/extras/salawat_minshawi.m4a"
        val dua = "/data/files/adhan/extras/dua_shaarawy.m4a"
        assertEquals(
            listOf("/data/files/adhan/tobar/full.m4a", dua),
            AdhanParts.withUsualAdhan(listOf("/data/files/adhan/tobar/fajr_full.m4a", dua), 0),
        )
        // «جرّب» with the salawat first: the adhan is the second.
        assertEquals(
            listOf(salawat, "/data/files/adhan/tobar/short.m4a"),
            AdhanParts.withUsualAdhan(listOf(salawat, "/data/files/adhan/tobar/fajr_short.m4a"), 1),
        )
    }

    @Test
    fun anythingElseThatDoesNotPlayHasNoStandIn() {
        val queue = listOf("/data/files/adhan/tobar/full.m4a", "/data/files/adhan/extras/dua_shaarawy.m4a")
        assertNull(AdhanParts.withUsualAdhan(queue, 0))
        assertNull(AdhanParts.withUsualAdhan(queue, 1))
        assertNull(AdhanParts.withUsualAdhan(queue, 2))
        assertNull(AdhanParts.withUsualAdhan(listOf("tone:"), 0))
        assertNull(AdhanParts.withUsualAdhan(emptyList(), 0))
    }
}
