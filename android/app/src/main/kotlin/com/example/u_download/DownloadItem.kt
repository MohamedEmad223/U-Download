package com.example.u_download

import org.json.JSONObject

/** status: queued, running, paused, done or failed */
class DownloadItem(
    val id: String,
    val url: String,
    val title: String,
    val thumbnail: String,
    val audio: Boolean,
    val label: String,
    /** Video height (720) or MP3 kbps (192). 0 means best available. */
    val quality: Int,
    /** Length of the video in seconds. 0 means unknown. */
    val seconds: Int = 0,
) {
    @Volatile
    var status = "queued"
    var percent = 0.0
    var eta = -1
    var finishing = false
    var size = 0L
    var uri = ""
    var mime = ""
    var error = ""

    val active get() = status == "queued" || status == "running"

    fun toJson(): JSONObject = JSONObject()
        .put("id", id).put("url", url).put("title", title)
        .put("thumbnail", thumbnail).put("audio", audio)
        .put("label", label).put("quality", quality).put("seconds", seconds)
        .put("status", status).put("percent", percent).put("eta", eta)
        .put("finishing", finishing).put("size", size)
        .put("uri", uri).put("mime", mime).put("error", error)

    companion object {
        fun fromJson(j: JSONObject) = DownloadItem(
            j.getString("id"), j.getString("url"), j.getString("title"),
            j.optString("thumbnail"), j.getBoolean("audio"),
            j.optString("label"), j.optInt("quality"), j.optInt("seconds"),
        ).apply {
            status = j.optString("status", "paused")
            percent = j.optDouble("percent", 0.0)
            size = j.optLong("size")
            uri = j.optString("uri")
            mime = j.optString("mime")
            error = j.optString("error")
        }
    }
}
