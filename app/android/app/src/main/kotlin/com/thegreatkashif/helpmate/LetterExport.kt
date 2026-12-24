package com.thegreatkashif.helpmate

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Writes only to the destination the user selects; no storage permission. */
internal class LetterExport(private val activity: Activity) {
    private companion object {
        const val REQUEST_CODE = 4908
        const val MAX_BYTES = 65536
    }

    private data class Pending(val bytes: ByteArray, val result: MethodChannel.Result)
    private var pending: Pending? = null

    fun attach(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, "helpmate/letter")
            .setMethodCallHandler { call, result ->
                val bytes = call.arguments as? ByteArray
                when {
                    call.method !in setOf("saveText", "saveWord", "savePdf") -> result.notImplemented()
                    pending != null -> result.error("busy", null, null)
                    bytes == null || bytes.isEmpty() || bytes.size > (if (call.method == "savePdf") 16 * 1024 * 1024 else MAX_BYTES) ->
                        result.error("invalid", null, null)
                    else -> {
                        pending = Pending(bytes, result)
                        try {
                            activity.startActivityForResult(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                val word = call.method == "saveWord"
                                val pdf = call.method == "savePdf"
                                type = if (pdf) "application/pdf" else if (word) "application/vnd.openxmlformats-officedocument.wordprocessingml.document" else "text/plain"
                                putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                                putExtra(Intent.EXTRA_TITLE, if (pdf) "helpmate.pdf" else if (word) "helpmate-letter.docx" else "helpmate-letter.txt")
                            }, REQUEST_CODE)
                        } catch (_: Exception) {
                            pending = null
                            result.error("picker", null, null)
                        }
                    }
                }
            }
    }

    fun complete(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val export = pending ?: return true
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK) {
            export.result.success(false)
        } else if (uri?.scheme != "content") {
            export.result.error("destination", null, null)
        } else {
            Thread {
              val ok = try {
                val output = requireNotNull(activity.contentResolver.openOutputStream(uri, "wt"))
                output.use { it.write(export.bytes) }
                true
              } catch (_: Exception) {
                false
              }
              activity.runOnUiThread {
                if (ok) export.result.success(true) else export.result.error("write", null, null)
              }
            }.start()
        }
        return true
    }

    fun cancel() {
        pending?.result?.success(false)
        pending = null
    }
}
