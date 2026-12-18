package echo.music.iad1tya.playback.audio

import java.io.Closeable

/** Lite fallback: classical DSP still analyzes beats; voice-aware avoidance is unavailable. */
class SileroVocalDetector(
  @Suppress("UNUSED_PARAMETER") model: ByteArray,
) : VocalDetector, Closeable {
  override fun vocals(pcm: MonoPcm): List<LongRange> = emptyList()
  override fun close() = Unit
}
