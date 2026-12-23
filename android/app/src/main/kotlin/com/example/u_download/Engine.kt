package com.example.u_download

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.system.Os
import android.util.Log
import android.webkit.MimeTypeMap
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import org.json.JSONArray
import java.io.File
import java.util.UUID
import java.util.concurrent.Executors

/** Holds the download list and does the work. Lives as long as the app process. */
object Engine {
    private const val TAG = "UDownload"
    private const val DAY = 24 * 60 * 60 * 1000L

    private lateinit var app: Context
    private val main = Handler(Looper.getMainLooper())
    private val lookups = Executors.newSingleThreadExecutor()
    private val downloads = Executors.newSingleThreadExecutor()
    private val items = mutableListOf<DownloadItem>()
    private var lastEmit = 0L

    /** Set by the screen while it is open. Called on the main thread. */
    var listener: ((String) -> Unit)? = null

    private val prefs get() = app.getSharedPreferences("udownload", Context.MODE_PRIVATE)

    @Synchronized
    fun start(context: Context) {
        if (::app.isInitialized) return
        app = context.applicationContext
        runCatching {
            val saved = JSONArray(prefs.getString("items", "[]"))
            for (i in 0 until saved.length()) items += DownloadItem.fromJson(saved.getJSONObject(i))
        }.onFailure { Log.e(TAG, "Could not read the saved list", it) }
        // Anything cut off when the app closed can be resumed.
        items.filter { it.active }.forEach { it.status = "paused" }
        // Sites change often, so keep the downloader fresh. Lookups wait
        // behind this, so no download starts while it is being replaced.
        lookups.execute {
            runCatching {
                prepare()
                if (isStale() && !hasActive()) updateNow()
            }.onFailure { Log.w(TAG, "Could not prepare or update the downloader", it) }
        }
    }

    private fun prepare() {
        YoutubeDL.init(app)
        FFmpeg.init(app)
    }

    // ---- Looking up a link ----

    fun lookup(url: String, done: (Result<String>) -> Unit) = lookups.execute {
        val result = runCatching {
            prepare()
            try {
                readInfo(url)
            } catch (first: Exception) {
                // Sites change often. Try once more with a newer engine.
                val old = isStale()
                if (!old || hasActive()) throw first
                if (runCatching { updateNow() }.isFailure) throw first
                readInfo(url)
            }
        }
        main.post { done(result) }
    }

    private fun readInfo(url: String): String {
        val request = request(url).addOption("--dump-json")
        return YoutubeDL.execute(request, null, null).out
            .lineSequence().first { it.startsWith("{") }
    }

    fun update(done: (Result<Unit>) -> Unit) = lookups.execute {
        val result = runCatching {
            check(!hasActive()) { "Wait for your downloads to finish, then update." }
            prepare()
            updateNow()
        }
        main.post { done(result) }
    }

    private fun isStale() = System.currentTimeMillis() - prefs.getLong("updated", 0) > DAY

    private fun updateNow() {
        YoutubeDL.updateYoutubeDL(app, YoutubeDL.UpdateChannel.STABLE)
        prefs.edit().putLong("updated", System.currentTimeMillis()).apply()
    }

    private fun request(url: String): YoutubeDLRequest {
        require(url.startsWith("http://") || url.startsWith("https://")) { "Not a web link" }
        return YoutubeDLRequest(url)
            .addOption("--no-playlist")
            .addOption("--playlist-items", "1")
    }

    // ---- Buttons ----

    @Synchronized
    fun add(
        url: String, title: String, thumbnail: String, audio: Boolean,
        label: String, quality: Int, seconds: Int, estimatedSize: Long,
    ) {
        val item = DownloadItem(
            UUID.randomUUID().toString(), url, title, thumbnail, audio, label, quality, seconds,
        )
        // The real size replaces this guess when the file is saved.
        item.size = estimatedSize
        items.add(0, item)
        queue(item)
    }

    @Synchronized
    fun pause(id: String) {
        val item = find(id) ?: return
        if (!item.active) return
        item.status = "paused"
        item.eta = -1
        stopProcess(id)
        changed()
    }

    @Synchronized
    fun resume(id: String) {
        val item = find(id) ?: return
        if (item.status == "paused" || item.status == "failed") queue(item)
    }

    @Synchronized
    fun pauseAll() = items.filter { it.active }.forEach { pause(it.id) }

    /** Cancels a download, or removes a finished one and its file. */
    @Synchronized
    fun delete(id: String) {
        val item = find(id) ?: return
        items.remove(item)
        item.status = "deleted"
        stopProcess(id)
        if (item.uri.isNotEmpty()) {
            runCatching { app.contentResolver.delete(Uri.parse(item.uri), null, null) }
                .onFailure { Log.w(TAG, "Could not delete the file", it) }
        }
        // Runs after the stopped download has let go of its files.
        downloads.execute { folder(id).deleteRecursively() }
        changed()
    }

    private fun queue(item: DownloadItem) {
        item.status = "queued"
        item.error = ""
        item.finishing = false
        changed()
        app.startForegroundService(Intent(app, DownloadService::class.java))
        downloads.execute { run(item) }
    }

    private fun stopProcess(id: String) {
        Thread { YoutubeDL.destroyProcessById(id) }.start()
    }

    // ---- Downloading, one at a time ----

    private fun run(item: DownloadItem) {
        if (!move(item, "queued", "running")) return
        try {
            prepare()
            val dir = folder(item.id).apply { mkdirs() }
            val reader = ProgressReader()
            val onLine: (Float, Long, String) -> Unit = { _, _, line ->
                // Covers a pause that came just before the process started.
                if (item.status != "running") stopProcess(item.id)
                else if (reader.read(line)) {
                    item.percent = reader.percent
                    item.eta = reader.etaSeconds
                    item.finishing = reader.finishing
                    emitSoon()
                }
            }
            try {
                YoutubeDL.execute(downloadRequest(item, dir, convert = true), item.id, onLine)
            } catch (e: Exception) {
                if (item.status != "running" || !item.audio) throw e
                // MP3 conversion failed. Keep the original sound instead.
                Log.w(TAG, "MP3 conversion failed, keeping original audio", e)
                YoutubeDL.execute(downloadRequest(item, dir, convert = false), item.id, onLine)
            }
            if (item.status != "running") return

            val ignored = listOf("part", "ytdl", "temp")
            val audioTypes = listOf("mp3", "m4a", "aac", "opus", "ogg", "webm", "mka", "flac", "wav")
            val file = dir.listFiles().orEmpty()
                .filter { it.isFile && it.extension.lowercase() !in ignored }
                // Never save a video when sound was asked for.
                .filter { !item.audio || it.extension.lowercase() in audioTypes }
                .maxByOrNull { it.length() } ?: error("No file was saved")
            val size = file.length()
            val (uri, mime) = publish(file, item.audio)
            synchronized(this) {
                if (item.status != "running") {
                    app.contentResolver.delete(uri, null, null)
                    return
                }
                item.uri = uri.toString()
                item.mime = mime
                item.size = size
                item.percent = 100.0
                item.status = "done"
            }
            dir.deleteRecursively()
        } catch (e: Exception) {
            // Paused or cancelled: the partial file stays so it can resume.
            if (move(item, "running", "failed")) {
                Log.e(TAG, "Download failed", e)
                item.error = shortError(e)
            }
        }
        changed()
    }

    private fun downloadRequest(item: DownloadItem, dir: File, convert: Boolean): YoutubeDLRequest {
        val r = request(item.url)
            .addOption("--continue")
            .addOption("--no-mtime")
            .addOption("--ffmpeg-location", ffmpegFolder().absolutePath)
            .addOption("--newline")
            .addOption("-o", "${dir.absolutePath}/%(title).80B.%(ext)s")
        if (item.audio) {
            if (convert) {
                r.addOption("-f", "ba/b")
                    .addOption("-x")
                    .addOption("--audio-format", "mp3")
                    .addOption("--audio-quality", "${item.quality}K")
            } else {
                r.addOption("-f", "ba[ext=m4a]/ba")
            }
        } else {
            val limit = if (item.quality > 0) "res:${item.quality}," else ""
            r.addOption("-f", "bv*+ba/b")
                .addOption("-S", "${limit}vcodec:h264,ext:mp4:m4a")
                .addOption("--merge-output-format", "mp4")
        }
        return r
    }

    /**
     * yt-dlp looks for programs called "ffmpeg" and "ffprobe", but Android
     * ships them as libffmpeg.so and libffprobe.so. Links give them the names.
     * The links are made again each time, because the library folder moves
     * when the app is updated.
     */
    private fun ffmpegFolder(): File {
        val folder = File(app.filesDir, "ffmpeg-bin").apply { mkdirs() }
        val libraries = File(app.applicationInfo.nativeLibraryDir)
        for ((name, library) in listOf("ffmpeg" to "libffmpeg.so", "ffprobe" to "libffprobe.so")) {
            val link = File(folder, name)
            link.delete()
            Os.symlink(File(libraries, library).absolutePath, link.absolutePath)
        }
        return folder
    }

    /** Copies the finished file to where the gallery and music apps look. */
    private fun publish(file: File, audio: Boolean): Pair<Uri, String> {
        val mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(file.extension.lowercase())
            ?: "application/octet-stream"
        val (collection, folder) = when {
            audio && mime.startsWith("audio/") ->
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI to Environment.DIRECTORY_MUSIC
            mime.startsWith("video/") ->
                MediaStore.Video.Media.EXTERNAL_CONTENT_URI to Environment.DIRECTORY_MOVIES
            else -> MediaStore.Downloads.EXTERNAL_CONTENT_URI to Environment.DIRECTORY_DOWNLOADS
        }
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, file.name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH, "$folder/UDownload")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val resolver = app.contentResolver
        val uri = resolver.insert(collection, values) ?: error("Could not save the file")
        try {
            val out = resolver.openOutputStream(uri) ?: error("Could not save the file")
            out.use { target -> file.inputStream().use { it.copyTo(target) } }
            resolver.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        return uri to mime
    }

    // ---- State ----

    @Synchronized
    private fun move(item: DownloadItem, from: String, to: String): Boolean {
        if (item.status != from) return false
        item.status = to
        changed()
        return true
    }

    private fun folder(id: String) = File(File(app.filesDir, "work"), id)
    private fun find(id: String) = items.find { it.id == id }

    @Synchronized
    fun hasActive() = items.any { it.active }

    @Synchronized
    fun current() = items.find { it.status == "running" } ?: items.find { it.active }

    @Synchronized
    fun snapshot(): String = JSONArray(items.map { it.toJson() }).toString()

    @Synchronized
    private fun changed() {
        prefs.edit().putString("items", snapshot()).apply()
        emit()
    }

    private fun emitSoon() {
        if (System.currentTimeMillis() - lastEmit > 300) emit()
    }

    private fun emit() {
        lastEmit = System.currentTimeMillis()
        val json = snapshot()
        main.post {
            listener?.invoke(json)
            DownloadService.refresh()
        }
    }

    fun shortError(e: Throwable): String {
        val text = e.message.orEmpty()
        return text.lineSequence().lastOrNull { it.startsWith("ERROR:") }
            ?.removePrefix("ERROR:")?.trim()?.take(300)
            ?: text.trim().take(300).ifEmpty { "Something went wrong" }
    }
}
