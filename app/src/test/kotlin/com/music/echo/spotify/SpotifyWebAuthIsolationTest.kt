package com.music.echo.spotify

import echo.music.iad1tya.utils.spotifyAuthOrigins
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SpotifyWebAuthIsolationTest {
  @Test
  fun spotifyCleanupIsLimitedToSpotifyOrigins() {
    assertTrue(spotifyAuthOrigins.isNotEmpty())
    assertTrue(spotifyAuthOrigins.all { it.startsWith("https://") && it.contains("spotify.com") })
    assertFalse(spotifyAuthOrigins.any { it.contains("youtube.com") || it.contains("googlevideo.com") })
  }
}
