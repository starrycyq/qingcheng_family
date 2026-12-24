package com.qingcheng.filetransfer
import com.qingcheng.ipc.IpcPlugin

import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.qingcheng.filetransfer/files"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(com.qingcheng.ipc.IpcPlugin())
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openFile" -> {
                    val path = call.argument<String>("path")
                    if (path != null) {
                        val file = File(path)
                        if (file.exists()) {
                            val uri = getUriForFile(file)
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, getMimeType(path))
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                            startActivity(intent)
                            result.success(true)
                        } else {
                            result.error("FILE_NOT_FOUND", "File does not exist: $path", null)
                        }
                    } else {
                        result.error("NO_PATH", "No path provided", null)
                    }
                }
                "openPath" -> {
                    val path = call.argument<String>("path")
                    if (path != null) {
                        val file = File(path)
                        if (file.exists() && file.isDirectory) {
                            // 用 ACTION_VIEW 打开目录，不设 MIME type，让系统找文件管理器
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                        data = Uri.parse("file://$path")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                            try {
                                startActivity(intent)
                                result.success(true)
                            } catch (e: Exception) {
                                // 没有文件管理器能打开目录，回退到分享路径
                                val shareIntent = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, path)
                    }
                                startActivity(Intent.createChooser(shareIntent, "目录路径"))
                                result.success(true)
                            }
                        } else {
                            result.error("PATH_NOT_FOUND", "Path does not exist or not a directory: $path", null)
                        }
                    } else {
                        result.error("NO_PATH", "No path provided", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getUriForFile(file: File): Uri {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            FileProvider.getUriForFile(this, "${packageName}.fileprovider", file)
        } else {
            Uri.fromFile(file)
        }
    }

    private fun getMimeType(path: String): String {
        val ext = path.substringAfterLast('.', "").lowercase()
        return when (ext) {
            "pdf" -> "application/pdf"
            "jpg", "jpeg" -> "image/jpeg"
            "png" -> "image/png"
            "gif" -> "image/gif"
            "mp4" -> "video/mp4"
            "mp3" -> "audio/mpeg"
            "doc" -> "application/msword"
            "docx" -> "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            "xls" -> "application/vnd.ms-excel"
            "xlsx" -> "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            "ppt" -> "application/vnd.ms-powerpoint"
            "pptx" -> "application/vnd.openxmlformats-officedocument.presentationml.presentation"
            "zip" -> "application/zip"
            "apk" -> "application/vnd.android.package-archive"
            "txt" -> "text/plain"
            else -> "*/*"
        }
    }
}