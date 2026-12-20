package echo.music.iad1tya.playback.audio

import java.io.Closeable

/**
 * Lite does not ship neural stem-separation models or ONNX Runtime.
 * Returning null leaves the original stereo mix untouched.
 */
class StemSeparator(
  @Suppress("UNUSED_PARAMETER") models: Map<Stem, ByteArray>,
) : Closeable {
  enum class Stem { VOCALS, DRUMS, BASS, OTHER }

  fun separate(
    left: FloatArray,
    right: FloatArray,
    shouldCancel: () -> Boolean = { false },
  ): Map<Stem, Array<FloatArray>>? = null

  override fun close() = Unit

  companion object {
    const val RATE = 44_100
  }
}
