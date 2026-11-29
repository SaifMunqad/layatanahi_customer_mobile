package com.layatanahi.store

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.Locale
import java.util.concurrent.Executors

internal class ProfileMediaChannelHandler(
    private val activity: FragmentActivity,
) : MethodChannel.MethodCallHandler {

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingResult: MethodChannel.Result? = null

    companion object {
        const val CHANNEL_NAME = "com.layatanahi.app/profile_media"
        private const val REQUEST_CODE_GALLERY_PERMISSION = 41001
        private const val REQUEST_CODE_PICK_GALLERY_IMAGE = 41002
        private const val MAX_DECODE_DIMENSION = 2048
        private const val MAX_RAW_READ_BYTES = 20 * 1024 * 1024 // 20 MB guard before downsampling

        private val SUPPORTED_MIME_TYPES = arrayOf(
            "image/jpeg",
            "image/png",
            "image/webp",
        )
    }

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickImageFromGallery" -> handlePickImageFromGallery(result)
            "compressSquareAvatar" -> handleCompressSquareAvatar(call, result)
            "openAppSettings" -> {
                try {
                    val intent = Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", activity.packageName, null),
                    ).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    activity.startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun handleCompressSquareAvatar(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        val rawBytes = call.argument<ByteArray>("bytes")
        if (rawBytes == null || rawBytes.isEmpty()) {
            result.success(null)
            return
        }
        val quality = (call.argument<Int>("quality") ?: 90).coerceIn(60, 96)
        executor.execute {
            val jpegBytes = try {
                val decoded = BitmapFactory.decodeByteArray(rawBytes, 0, rawBytes.size)
                if (decoded == null) {
                    null
                } else {
                    val side = minOf(decoded.width, decoded.height)
                    val squareBitmap = if (decoded.width == decoded.height) {
                        decoded
                    } else {
                        val x = (decoded.width - side) / 2
                        val y = (decoded.height - side) / 2
                        Bitmap.createBitmap(decoded, x, y, side, side).also {
                            decoded.recycle()
                        }
                    }
                    try {
                        val out = ByteArrayOutputStream()
                        squareBitmap.compress(Bitmap.CompressFormat.JPEG, quality, out)
                        out.toByteArray()
                    } finally {
                        squareBitmap.recycle()
                    }
                }
            } catch (_: Exception) {
                null
            }
            mainHandler.post { result.success(jpegBytes) }
        }
    }

    private fun handlePickImageFromGallery(result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.success(
                mapOf(
                    "status" to "error",
                    "message" to "Another image selection is already in progress.",
                ),
            )
            return
        }

        pendingResult = result
        if (hasGalleryPermission()) {
            launchGalleryPicker()
            return
        }

        ActivityCompat.requestPermissions(
            activity,
            requiredGalleryPermissions(),
            REQUEST_CODE_GALLERY_PERMISSION,
        )
    }

    private fun requiredGalleryPermissions(): Array<String> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            arrayOf(
                Manifest.permission.READ_MEDIA_IMAGES,
                Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
            )
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            arrayOf(Manifest.permission.READ_MEDIA_IMAGES)
        } else {
            arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE)
        }
    }

    private fun hasGalleryPermission(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            val fullGranted = ContextCompat.checkSelfPermission(
                activity,
                Manifest.permission.READ_MEDIA_IMAGES,
            ) == PackageManager.PERMISSION_GRANTED
            val partialGranted = ContextCompat.checkSelfPermission(
                activity,
                Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
            ) == PackageManager.PERMISSION_GRANTED
            return fullGranted || partialGranted
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            return ContextCompat.checkSelfPermission(
                activity,
                Manifest.permission.READ_MEDIA_IMAGES,
            ) == PackageManager.PERMISSION_GRANTED
        }
        return ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.READ_EXTERNAL_STORAGE,
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE_GALLERY_PERMISSION) {
            return false
        }
        val activeResult = pendingResult ?: return true

        val granted = hasGalleryPermission() ||
            grantResults.any { it == PackageManager.PERMISSION_GRANTED }
        if (granted) {
            launchGalleryPicker()
            return true
        }

        val primaryPerm = requiredGalleryPermissions().first()
        val canAskAgain = ActivityCompat.shouldShowRequestPermissionRationale(
            activity,
            primaryPerm,
        )
        pendingResult = null
        activeResult.success(
            mapOf(
                "status" to if (canAskAgain) "denied" else "permanently_denied",
            ),
        )
        return true
    }

    private fun launchGalleryPicker() {
        try {
            val pickIntent = Intent(Intent.ACTION_PICK).apply {
                setDataAndType(
                    MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                    "image/*",
                )
                putExtra(Intent.EXTRA_MIME_TYPES, SUPPORTED_MIME_TYPES)
            }

            val resolvedIntent = if (pickIntent.resolveActivity(activity.packageManager) != null) {
                pickIntent
            } else {
                Intent(Intent.ACTION_GET_CONTENT).apply {
                    type = "image/*"
                    addCategory(Intent.CATEGORY_OPENABLE)
                    putExtra(Intent.EXTRA_MIME_TYPES, SUPPORTED_MIME_TYPES)
                }
            }

            activity.startActivityForResult(resolvedIntent, REQUEST_CODE_PICK_GALLERY_IMAGE)
        } catch (e: Exception) {
            val activeResult = pendingResult
            pendingResult = null
            activeResult?.success(
                mapOf(
                    "status" to "error",
                    "message" to (e.localizedMessage ?: "Unable to open gallery."),
                ),
            )
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE_PICK_GALLERY_IMAGE) {
            return false
        }
        val activeResult = pendingResult ?: return true
        pendingResult = null

        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            activeResult.success(mapOf("status" to "cancelled"))
            return true
        }

        val uri = data.data!!
        executor.execute {
            val payload = readPickedImage(uri)
            mainHandler.post { activeResult.success(payload) }
        }
        return true
    }

    private fun readPickedImage(uri: Uri): Map<String, Any> {
        return try {
            val resolver = activity.contentResolver
            val rawMime = resolver.getType(uri)?.lowercase(Locale.US)?.trim()
            val fileName = resolveFileName(uri, rawMime)

            if (rawMime != null &&
                rawMime.startsWith("image/") &&
                rawMime != "image/jpeg" &&
                rawMime != "image/jpg" &&
                rawMime != "image/png" &&
                rawMime != "image/webp"
            ) {
                // Re-encode non-standard formats (e.g., HEIC/BMP) to JPEG if decodable.
                val converted = decodeAndDownsampleToJpeg(uri)
                if (converted != null) {
                    return mapOf(
                        "status" to "picked",
                        "bytes" to converted,
                        "fileName" to replaceExtension(fileName, "jpg"),
                        "mimeType" to "image/jpeg",
                    )
                }
                return mapOf("status" to "unsupported_format")
            }

            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            resolver.openInputStream(uri)?.use { stream ->
                BitmapFactory.decodeStream(stream, null, bounds)
            }
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                return mapOf("status" to "unsupported_format")
            }

            val needsDownsample =
                bounds.outWidth > MAX_DECODE_DIMENSION ||
                    bounds.outHeight > MAX_DECODE_DIMENSION

            if (needsDownsample) {
                val downsampled = decodeAndDownsampleToJpeg(uri, bounds)
                    ?: return mapOf("status" to "unsupported_format")
                return mapOf(
                    "status" to "picked",
                    "bytes" to downsampled,
                    "fileName" to replaceExtension(fileName, "jpg"),
                    "mimeType" to "image/jpeg",
                )
            }

            val rawBytes = resolver.openInputStream(uri)?.use { input ->
                val buffer = ByteArrayOutputStream()
                val chunk = ByteArray(16 * 1024)
                var total = 0
                while (true) {
                    val read = input.read(chunk)
                    if (read == -1) break
                    total += read
                    if (total > MAX_RAW_READ_BYTES) {
                        return@use null
                    }
                    buffer.write(chunk, 0, read)
                }
                buffer.toByteArray()
            }

            if (rawBytes == null || rawBytes.isEmpty()) {
                val downsampled = decodeAndDownsampleToJpeg(uri, bounds)
                    ?: return mapOf("status" to "file_too_large")
                return mapOf(
                    "status" to "picked",
                    "bytes" to downsampled,
                    "fileName" to replaceExtension(fileName, "jpg"),
                    "mimeType" to "image/jpeg",
                )
            }

            val effectiveMime = when (rawMime ?: bounds.outMimeType?.lowercase(Locale.US)?.trim()) {
                "image/png" -> "image/png"
                "image/webp" -> "image/webp"
                else -> "image/jpeg"
            }
            val safeFileName = ensureSupportedExtension(fileName, effectiveMime)

            mapOf(
                "status" to "picked",
                "bytes" to rawBytes,
                "fileName" to safeFileName,
                "mimeType" to effectiveMime,
            )
        } catch (e: Exception) {
            mapOf(
                "status" to "error",
                "message" to (e.localizedMessage ?: "Failed to read selected image."),
            )
        }
    }

    private fun decodeAndDownsampleToJpeg(
        uri: Uri,
        existingBounds: BitmapFactory.Options? = null,
    ): ByteArray? {
        val resolver = activity.contentResolver
        val bounds = existingBounds ?: BitmapFactory.Options().apply {
            inJustDecodeBounds = true
            resolver.openInputStream(uri)?.use { stream ->
                BitmapFactory.decodeStream(stream, null, this)
            }
        }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
            return null
        }

        var sampleSize = 1
        var halfW = bounds.outWidth / 2
        var halfH = bounds.outHeight / 2
        while (halfW / sampleSize >= MAX_DECODE_DIMENSION ||
            halfH / sampleSize >= MAX_DECODE_DIMENSION
        ) {
            sampleSize *= 2
        }

        val decodeOpts = BitmapFactory.Options().apply {
            inSampleSize = sampleSize
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        val bitmap = resolver.openInputStream(uri)?.use { stream ->
            BitmapFactory.decodeStream(stream, null, decodeOpts)
        } ?: return null

        return try {
            val out = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
            out.toByteArray()
        } finally {
            bitmap.recycle()
        }
    }

    private fun resolveFileName(uri: Uri, mimeType: String?): String {
        var name: String? = null
        try {
            activity.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (idx >= 0 && cursor.moveToFirst()) {
                    name = cursor.getString(idx)
                }
            }
        } catch (_: Exception) {
        }
        val clean = name?.trim().orEmpty()
        if (clean.isNotEmpty()) {
            return clean
        }
        return when (mimeType) {
            "image/png" -> "avatar.png"
            "image/webp" -> "avatar.webp"
            else -> "avatar.jpg"
        }
    }

    private fun replaceExtension(fileName: String, ext: String): String {
        val dot = fileName.lastIndexOf('.')
        val base = if (dot > 0) fileName.substring(0, dot) else fileName
        return "$base.$ext"
    }

    private fun ensureSupportedExtension(fileName: String, mimeType: String): String {
        val dot = fileName.lastIndexOf('.')
        val ext = if (dot >= 0 && dot < fileName.length - 1) {
            fileName.substring(dot + 1).lowercase(Locale.US)
        } else {
            ""
        }
        if (ext in setOf("jpg", "jpeg", "png", "webp")) {
            return fileName
        }
        val targetExt = when (mimeType) {
            "image/png" -> "png"
            "image/webp" -> "webp"
            else -> "jpg"
        }
        return replaceExtension(fileName, targetExt)
    }
}
