package echo.music.iad1tya.playback.audio

/** Beats and first beats of bars found in a stretch of audio, in ms from its start. */
class TrackedBeats(val beatsMs: DoubleArray, val downbeatsMs: DoubleArray)

/** Finds the beats of a stretch of audio. */
fun interface BeatTracker {
  fun track(pcm: MonoPcm): TrackedBeats?
}
