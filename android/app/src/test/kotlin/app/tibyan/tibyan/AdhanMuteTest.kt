package app.tibyan.tibyan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AdhanMuteTest {
    @Test
    fun aPressTogglesMuteAndAnotherPressUndoesIt() {
        val m = AdhanMute()
        assertFalse(m.muted)
        assertTrue(m.toggle())
        assertTrue(m.muted)
        assertFalse(m.toggle())
        assertFalse(m.muted)
    }

    @Test
    fun resetClearsMuteAtTheEndOfTheAdhan() {
        val m = AdhanMute()
        m.toggle()
        m.reset()
        assertFalse(m.muted)
    }

    @Test
    fun mutedPlayerIsSilentAndUnmutedIsFull() {
        assertEquals(0f, AdhanMute.playerVolume(true), 0f)
        assertEquals(1f, AdhanMute.playerVolume(false), 0f)
    }
}
