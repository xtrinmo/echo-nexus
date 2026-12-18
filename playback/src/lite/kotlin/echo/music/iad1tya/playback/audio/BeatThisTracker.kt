package echo.music.iad1tya.playback.audio

import java.io.Closeable

/**
 * Lite fallback: neural beat inference is not shipped. BeatAnalyzer's classical DSP path remains
 * active whenever this tracker returns null.
 */
class BeatThisTracker(
  @Suppress("UNUSED_PARAMETER") melModel: ByteArray,
  @Suppress("UNUSED_PARAMETER") beatModel: ByteArray,
) : BeatTracker, Closeable {
  override fun track(pcm: MonoPcm): TrackedBeats? = null
  override fun close() = Unit
}
