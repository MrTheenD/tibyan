package app.tibyan.tibyan

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AdhkarHealthTest {
    private fun r(
        notifications: Boolean = true,
        channel: Boolean = true,
        exact: Boolean = true,
        battery: Boolean = true,
        audio: Boolean = true,
    ) = AdhkarHealth.Report(notifications, channel, exact, battery, audio)

    @Test
    fun allFineBlocksNothing() {
        assertEquals(emptyList<String>(), AdhkarHealth.blocking(r(battery = false)))
    }

    @Test
    fun blockingInFixOrder() {
        assertEquals(
            listOf("channel", "exact", "audio"),
            AdhkarHealth.blocking(r(channel = false, exact = false, audio = false)),
        )
        assertEquals(
            "notifications",
            AdhkarHealth.blocking(r(notifications = false, channel = false)).first(),
        )
    }

    @Test
    fun noticeOncePerDayAndOnlyWhenItCanShow() {
        assertTrue(AdhkarHealth.shouldNotify(r(exact = false), null, "2026-345"))
        assertFalse(AdhkarHealth.shouldNotify(r(exact = false), "2026-345", "2026-345"))
        assertTrue(AdhkarHealth.shouldNotify(r(exact = false), "2026-344", "2026-345"))
        assertFalse(AdhkarHealth.shouldNotify(r(notifications = false, exact = false), null, "2026-345"))
        assertFalse(AdhkarHealth.shouldNotify(r(battery = false), null, "2026-345"))
    }
}
