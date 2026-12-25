package org.disastermesh.app

import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.async
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.disastermesh.app.nearby.PayloadTracker
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class PayloadTrackerTest {
    @Test
    fun `send resolves true only after the transport confirms`() = runTest {
        val tracker = PayloadTracker()
        tracker.register(1L, "ep1")
        val result = async { tracker.await(1L) }
        runCurrent()
        assertFalse(result.isCompleted)
        tracker.complete(1L, true)
        assertTrue(result.await())
        assertEquals(0, tracker.size)
    }

    @Test
    fun `transfer failure resolves false`() = runTest {
        val tracker = PayloadTracker()
        tracker.register(2L, "ep1")
        val result = async { tracker.await(2L) }
        tracker.complete(2L, false)
        assertFalse(result.await())
    }

    @Test
    fun `no confirmation within the timeout resolves false`() = runTest {
        val tracker = PayloadTracker(timeoutMs = 1_000)
        tracker.register(3L, "ep1")
        val result = async { tracker.await(3L) }
        advanceTimeBy(1_001)
        assertFalse(result.await())
        assertEquals(0, tracker.size)
    }

    @Test
    fun `disconnect fails only that endpoint's payloads`() = runTest {
        val tracker = PayloadTracker()
        tracker.register(4L, "gone")
        tracker.register(5L, "still-here")
        val lost = async { tracker.await(4L) }
        val kept = async { tracker.await(5L) }
        runCurrent()
        tracker.failEndpoint("gone")
        assertFalse(lost.await())
        assertFalse(kept.isCompleted)
        tracker.complete(5L, true)
        assertTrue(kept.await())
    }

    @Test
    fun `unknown payload id is not confirmed`() = runTest {
        assertFalse(PayloadTracker().await(99L))
    }
}
