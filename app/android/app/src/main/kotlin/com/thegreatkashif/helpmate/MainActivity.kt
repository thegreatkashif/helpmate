package com.thegreatkashif.helpmate

import android.app.ActivityManager
import android.content.Intent
import android.provider.OpenableColumns
import java.io.InputStream
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private val letterExport = LetterExport(this)
    private var stream: InputStream? = null
    private var selected: android.net.Uri? = null
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        configurePicker(engine)
        configureDocuments(engine)
        letterExport.attach(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "helpmate/device")
            .setMethodCallHandler { call, result ->
                if (call.method == "offlineSpeech") {
                    result.success(Build.VERSION.SDK_INT >= 31 && android.speech.SpeechRecognizer.isOnDeviceRecognitionAvailable(this))
                    return@setMethodCallHandler
                }
                if (call.method != "profile") {
                    result.notImplemented()
                } else {
                    val memory = ActivityManager.MemoryInfo()
                    (getSystemService(ACTIVITY_SERVICE) as ActivityManager).getMemoryInfo(memory)
                    result.success(mapOf("ram" to memory.totalMem, "free" to filesDir.usableSpace,
                        "abi" to Build.SUPPORTED_ABIS.first()))
                }
            }
    }

    private fun configurePicker(engine: FlutterEngine) {
        val messenger = engine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "helpmate/picker").setMethodCallHandler { call, result ->
            if (call.method != "pick") {
                result.notImplemented()
            } else if (pending != null) {
                result.error("busy", null, null)
            } else {
                pending = result
                try {
                    startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                        type = "*/*"
                    }, 4907)
                } catch (_: Exception) {
                    pending = null
                    result.error("picker", null, null)
                }
            }
        }
        // Read bounded chunks off the UI thread, including for files over 2 GiB.
        MethodChannel(messenger, "helpmate/stream",
            io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "read" -> {
                        val input = stream ?: requireNotNull(
                            contentResolver.openInputStream(requireNotNull(selected))
                        ).also { stream = it }
                        val bytes = ByteArray(512 * 1024)
                        val count = input.read(bytes)
                        result.success(if (count < 0) null else bytes.copyOf(count))
                    }
                    "close" -> {
                        val old = stream
                        stream = null
                        selected = null
                        old?.close()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                result.error("read", null, null)
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (letterExport.complete(requestCode, resultCode, data)) return
        if (requestCode != 4907) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        if (uri.scheme != "content") {
            result.error("source", null, null)
            return
        }
        try {
            val columns = arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
            val info = contentResolver.query(uri, columns, null, null, null)?.use {
                require(it.moveToFirst())
                mapOf("name" to it.getString(0), "size" to it.getLong(1))
            }
            requireNotNull(info)
            selected = uri
            result.success(info)
        } catch (_: Exception) {
            result.error("metadata", null, null)
        }
    }

    override fun onDestroy() {
        letterExport.cancel()
        runCatching { stream?.close() }
        super.onDestroy()
    }
}
