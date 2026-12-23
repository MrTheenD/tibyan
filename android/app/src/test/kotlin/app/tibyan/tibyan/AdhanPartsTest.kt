package app.tibyan.tibyan

import org.junit.Assert.assertFalse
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
    }
}
