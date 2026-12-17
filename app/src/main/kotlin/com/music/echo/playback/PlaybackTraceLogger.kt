package echo.music.iad1tya.playback

import android.content.Context
import android.content.Intent
import android.widget.Toast
import androidx.core.content.FileProvider
import java.io.File
import java.util.Locale

/**
 * Small shareable playback trace. Only fixed, sanitized fields are accepted: never pass URLs,
 * headers, tokens, cookies, media IDs, song titles, artist names, or exception messages here.
 */
object PlaybackTraceLogger {
  private const val FILE_NAME = "playback-trace.log"
  private const val MAX_BYTES = 128 * 1024
  private val lock = Any()

  fun record(
    context: Context,
    event: String,
    source: String,
    result: String,
    elapsedMs: Long? = null,
    errorCode: Int? = null,
  ) {
    val safeEvent = safeField(event)
    val safeSource = safeField(source)
    val safeResult = safeField(result)
    val line =
      buildString {
        append(System.currentTimeMillis())
        append(" event=").append(safeEvent)
        append(" source=").append(safeSource)
        append(" result=").append(safeResult)
        elapsedMs?.let { append(" elapsedMs=").append(it.coerceAtLeast(0L)) }
        errorCode?.let { append(" errorCode=").append(it) }
        append('\n')
      }

    val appContext = context.applicationContext
    runCatching {
      synchronized(lock) {
        val file = File(appContext.filesDir, FILE_NAME)
        file.appendText(line)
        if (file.length() > MAX_BYTES) {
          val tail = file.readBytes().takeLast(MAX_BYTES).toByteArray()
          file.writeBytes(tail)
        }
      }
    }
    android.util.Log.i("PlaybackTrace", line.trim())
  }

  fun share(context: Context) {
    val appContext = context.applicationContext
    val source = File(appContext.filesDir, FILE_NAME)
    if (!source.exists() || source.length() == 0L) {
      Toast.makeText(context, "No playback trace yet. Play a song first.", Toast.LENGTH_SHORT).show()
      return
    }

    runCatching {
      val directory = File(appContext.cacheDir, "playback-trace").apply { mkdirs() }
      directory.listFiles()?.forEach { it.delete() }
      val copy = File(directory, FILE_NAME)
      source.copyTo(copy, overwrite = true)
      val uri = FileProvider.getUriForFile(appContext, appContext.packageName + ".FileProvider", copy)
      val send =
        Intent(Intent.ACTION_SEND)
          .setType("text/plain")
          .putExtra(Intent.EXTRA_STREAM, uri)
          .putExtra(Intent.EXTRA_SUBJECT, "Echo Nexus redacted playback trace")
          .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
      context.startActivity(
        Intent.createChooser(send, "Share playback trace")
          .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
      )
    }.onFailure {
      Toast.makeText(context, "Could not share playback trace", Toast.LENGTH_SHORT).show()
    }
  }

  private fun safeField(value: String): String =
    value.lowercase(Locale.ROOT)
      .filter { it in 'a'..'z' || it in '0'..'9' || it == '_' || it == '-' }
      .take(24)
      .ifBlank { "unknown" }
}
