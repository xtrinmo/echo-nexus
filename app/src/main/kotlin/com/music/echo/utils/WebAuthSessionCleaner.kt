package echo.music.iad1tya.utils

import android.content.Context
import android.net.Uri
import android.webkit.CookieManager
import android.webkit.WebStorage
import android.webkit.WebView
import kotlin.coroutines.resume
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext

/**
 * Only Spotify origins are owned by Spotify authentication. In particular, never call
 * removeAllCookies() or WebStorage.deleteAllData(): PoTokenWebView depends on YouTube state.
 */
internal val spotifyAuthOrigins =
  listOf(
    "https://open.spotify.com",
    "https://accounts.spotify.com",
    "https://spotify.com",
  )

private fun clearSpotifyWebStorage() {
  val storage = WebStorage.getInstance()
  spotifyAuthOrigins.forEach(storage::deleteOrigin)
}

private fun clearSpotifyCookies(cookieManager: CookieManager) {
  spotifyAuthOrigins.forEach { origin ->
    val host = Uri.parse(origin).host ?: return@forEach
    val names =
      cookieManager.getCookie(origin)
        ?.split(";")
        ?.mapNotNull { part ->
          val separator = part.indexOf('=')
          part.takeIf { separator > 0 }?.substring(0, separator)?.trim()
        }
        ?.distinct()
        .orEmpty()

    names.forEach { name ->
      // Domain-scoped expiry is limited to spotify.com and its subdomains.
      cookieManager.setCookie(
        origin,
        "$name=; Max-Age=0; Path=/; Domain=$host; Secure",
      )
      cookieManager.setCookie(
        origin,
        "$name=; Max-Age=0; Path=/; Domain=.spotify.com; Secure",
      )
    }
  }
  cookieManager.flush()
}

/** Synchronous compatibility entry point; deletion is scheduled for Spotify origins only. */
fun clearPlaybackWebAuthSession(context: Context) {
  clearSpotifyWebStorage()
  clearSpotifyCookies(CookieManager.getInstance())
}

/** Clears Spotify cookies and WebStorage without touching YouTube or other WebView origins. */
suspend fun clearWebAuthSession(context: Context) {
  withContext(Dispatchers.Main.immediate) {
    clearSpotifyWebStorage()
    val cookieManager = CookieManager.getInstance()
    spotifyAuthOrigins.forEach { origin ->
      val host = Uri.parse(origin).host ?: return@forEach
      val names =
        cookieManager.getCookie(origin)
          ?.split(";")
          ?.mapNotNull { part ->
            val separator = part.indexOf('=')
            part.takeIf { separator > 0 }?.substring(0, separator)?.trim()
          }
          ?.distinct()
          .orEmpty()

      names.forEach { name ->
        suspendCancellableCoroutine<Unit> { continuation ->
          cookieManager.setCookie(
            origin,
            "$name=; Max-Age=0; Path=/; Domain=$host; Secure",
          ) {
            if (continuation.isActive) continuation.resume(Unit)
          }
        }
        suspendCancellableCoroutine<Unit> { continuation ->
          cookieManager.setCookie(
            origin,
            "$name=; Max-Age=0; Path=/; Domain=.spotify.com; Secure",
          ) {
            if (continuation.isActive) continuation.resume(Unit)
          }
        }
      }
    }
    cookieManager.flush()
  }
}

fun resetAuthWebViewSession(
  context: Context,
  webView: WebView,
  clearCookies: Boolean = true,
  onReady: () -> Unit,
) {
  webView.stopLoading()
  webView.clearHistory()
  webView.clearFormData()
  webView.clearCache(true)
  clearSpotifyWebStorage()

  val cookieManager = CookieManager.getInstance()
  cookieManager.setAcceptCookie(true)
  cookieManager.setAcceptThirdPartyCookies(webView, true)
  if (!clearCookies) {
    onReady()
    return
  }

  clearSpotifyCookies(cookieManager)
  cookieManager.setAcceptCookie(true)
  cookieManager.setAcceptThirdPartyCookies(webView, true)
  onReady()
}
