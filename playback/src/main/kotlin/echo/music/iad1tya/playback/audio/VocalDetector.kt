package echo.music.iad1tya.playback.audio

/** Where a stretch of audio has a voice (singing, rap), as ms ranges from its start. */
fun interface VocalDetector {
  fun vocals(pcm: MonoPcm): List<LongRange>
}
