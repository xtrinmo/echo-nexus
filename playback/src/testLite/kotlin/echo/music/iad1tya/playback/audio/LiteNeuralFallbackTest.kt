package echo.music.iad1tya.playback.audio

import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class LiteNeuralFallbackTest {
  @Test
  fun beatTrackerReturnsNullSoClassicalDspCanTakeOver() {
    val tracker = BeatThisTracker(byteArrayOf(), byteArrayOf())
    try {
      assertNull(tracker.track(MonoPcm(FloatArray(22_050), 22_050)))
    } finally {
      tracker.close()
    }
  }

  @Test
  fun vocalDetectorReturnsNoNeuralSegments() {
    val detector = SileroVocalDetector(byteArrayOf())
    try {
      assertTrue(detector.vocals(MonoPcm(FloatArray(16_000), 16_000)).isEmpty())
    } finally {
      detector.close()
    }
  }
}
