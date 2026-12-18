package com.music.echo.extensions

import kotlinx.coroutines.delay
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AddonResolutionTimeoutTest {
  @Test
  fun slowAddonResolutionReturnsNullForYoutubeFallback() = runBlocking {
    val result =
      resolveAddonWithinTimeout(timeoutMs = 10L) {
        delay(100L)
        "late stream"
      }

    assertNull(result)
  }

  @Test
  fun onlyRateLimitStatusesActivatePacing() {
    assertTrue(isAddonPacingStatus(429))
    assertTrue(isAddonPacingStatus(503))
    assertFalse(isAddonPacingStatus(500))
    assertFalse(isAddonPacingStatus(404))
  }

  @Test
  fun productionAddonDeadlineIsAtMostEightSeconds() {
    assertEquals(8_000L, ADDON_RESOLUTION_TIMEOUT_MS)
  }
}
