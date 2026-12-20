package com.thegreatkashif.helpmate

import android.graphics.*
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import androidx.exifinterface.media.ExifInterface
import com.googlecode.tesseract.android.TessBaseAPI
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File

// Run rasterization and OCR on a serial worker. Never retain the user's page.
fun MainActivity.configureDocuments(engine: FlutterEngine) {
    val messenger = engine.dartExecutor.binaryMessenger
    MethodChannel(messenger, "helpmate/document", StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
        if (call.method != "read") {
            result.notImplemented()
            return@setMethodCallHandler
        }
        try {
            val data = requireNotNull(call.argument<ByteArray>("bytes"))
            val index = requireNotNull(call.argument<Int>("index"))
            val (bitmap, pages) = if (call.argument<Boolean>("pdf") == true)
                renderPage(data, index) else Pair(decodePhoto(data), 1)
            val text = try {
                recognize(bitmap, call.argument<Boolean>("hindi") == true)
            } finally {
                bitmap.recycle()
            }
            result.success(mapOf("text" to text, "pages" to pages))
        } catch (_: Exception) {
            result.error("document", null, null)
        } catch (_: LinkageError) {
            result.error("engine", null, null)
        }
    }
}

private fun MainActivity.renderPage(data: ByteArray, index: Int): Pair<Bitmap, Int> {
    val file = File.createTempFile("page", ".pdf", cacheDir)
    try {
        file.writeBytes(data)
        val fd = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        file.delete()
        fd.use {
            PdfRenderer(it).use { pdf ->
                pdf.openPage(index).use { page ->
                    val scale = 2048.0 / maxOf(page.width, page.height)
                    val image = Bitmap.createBitmap((page.width * scale).toInt(),
                        (page.height * scale).toInt(), Bitmap.Config.ARGB_8888)
                    image.eraseColor(Color.WHITE)
                    page.render(image, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                    return Pair(image, pdf.pageCount)
                }
            }
        }
    } finally {
        file.delete()
    }
}

private fun decodePhoto(data: ByteArray): Bitmap {
    val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeByteArray(data, 0, data.size, options)
    require(options.outWidth in 1..32768 && options.outHeight in 1..32768)
    options.inJustDecodeBounds = false
    // BitmapFactory treats zero as one, but the sampling calculation divides by it.
    options.inSampleSize = 1
    while (maxOf(options.outWidth, options.outHeight) / options.inSampleSize > 2560)
        options.inSampleSize *= 2
    val photo = requireNotNull(BitmapFactory.decodeByteArray(data, 0, data.size, options))
    val rotation = ExifInterface(data.inputStream()).rotationDegrees
    if (rotation == 0) return photo
    val transform = Matrix().apply { postRotate(rotation.toFloat()) }
    return Bitmap.createBitmap(photo, 0, 0, photo.width, photo.height, transform, true)
        .also { if (it !== photo) photo.recycle() }
}

private fun MainActivity.recognize(bitmap: Bitmap, hindi: Boolean): String {
    val root = File(noBackupFilesDir, "ocr-4.1")
    val dir = File(root, "tessdata").apply { mkdirs() }
    for (lang in listOf("eng", "hin")) {
        val file = File(dir, "$lang.traineddata")
        if (!file.exists()) {
            val tmp = File(dir, "$lang.part")
            assets.open("tessdata/${file.name}").use { input ->
                tmp.outputStream().use { input.copyTo(it) }
            }
            check(tmp.renameTo(file))
        }
    }
    val api = TessBaseAPI()
    try {
        check(api.init(root.absolutePath, if (hindi) "hin+eng" else "eng+hin"))
        api.setImage(bitmap)
        val original = api.getUTF8Text().orEmpty()
        val confidence = api.meanConfidence()
        if (original.isNotBlank() && confidence >= 70) return original
        // Retry weak layouts such as receipts and separated form fields.
        api.pageSegMode = TessBaseAPI.PageSegMode.PSM_SPARSE_TEXT
        api.setImage(bitmap)
        val sparse = api.getUTF8Text().orEmpty()
        return if (sparse.isNotBlank() && (original.isBlank() ||
            api.meanConfidence() > confidence && sparse.length >= original.length / 2))
            sparse else original
    } finally {
        api.recycle()
    }
}
