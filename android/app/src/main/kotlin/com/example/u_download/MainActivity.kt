package com.example.u_download

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var sharedText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        Engine.start(this)
        sharedText = textFrom(intent)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        channel = MethodChannel(messenger, "udownload/actions").also {
            it.setMethodCallHandler(::onCall)
        }
        EventChannel(messenger, "udownload/items").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                Engine.listener = { sink.success(it) }
                sink.success(Engine.snapshot())
            }

            override fun onCancel(arguments: Any?) {
                Engine.listener = null
            }
        })
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        Engine.listener = null
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        textFrom(intent)?.let { channel?.invokeMethod("shared", it) }
    }

    private fun textFrom(intent: Intent?): String? =
        if (intent?.action == Intent.ACTION_SEND) intent.getStringExtra(Intent.EXTRA_TEXT) else null

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        fun id() = call.argument<String>("id").orEmpty()
        when (call.method) {
            "takeShared" -> {
                result.success(sharedText)
                sharedText = null
            }
            "lookup" -> Engine.lookup(call.argument<String>("url").orEmpty()) { r ->
                r.fold({ result.success(it) }, { result.error("lookup", Engine.shortError(it), null) })
            }
            "update" -> Engine.update { r ->
                r.fold({ result.success(null) }, { result.error("update", Engine.shortError(it), null) })
            }
            "add" -> {
                if (Build.VERSION.SDK_INT >= 33) {
                    requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
                }
                Engine.add(
                    call.argument<String>("url").orEmpty(),
                    call.argument<String>("title").orEmpty(),
                    call.argument<String>("thumbnail").orEmpty(),
                    call.argument<Boolean>("audio") ?: false,
                    call.argument<String>("label").orEmpty(),
                    call.argument<Number>("quality")?.toInt() ?: 0,
                    call.argument<Number>("seconds")?.toInt() ?: 0,
                    call.argument<Number>("size")?.toLong() ?: 0L,
                )
                result.success(null)
            }
            "pause" -> { Engine.pause(id()); result.success(null) }
            "resume" -> { Engine.resume(id()); result.success(null) }
            "delete" -> { Engine.delete(id()); result.success(null) }
            "open", "share" -> launch(call, result)
            else -> result.notImplemented()
        }
    }

    private fun launch(call: MethodCall, result: MethodChannel.Result) {
        val uri = Uri.parse(call.argument<String>("uri"))
        val mime = call.argument<String>("mime")
        val intent = if (call.method == "open") {
            Intent(Intent.ACTION_VIEW).setDataAndType(uri, mime)
        } else {
            Intent(Intent.ACTION_SEND).setType(mime).putExtra(Intent.EXTRA_STREAM, uri)
        }.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        try {
            startActivity(if (call.method == "open") intent else Intent.createChooser(intent, null))
            result.success(null)
        } catch (e: ActivityNotFoundException) {
            result.error("open", "No app on this phone can open the file.", null)
        }
    }
}
