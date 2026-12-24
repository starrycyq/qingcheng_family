package com.qingcheng.ipc

import android.content.ContentValues
import android.content.Context
import android.net.Uri
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/// IPC ContentProvider 插件
///
/// Dart 侧通过 MethodChannel 调用，Native 侧通过 ContentResolver
/// 跨 app 读写 ContentProvider（content://{package}.ipc/ipc/{key}）。
class IpcPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: android.app.Activity? = null

    override fun onAttachedToEngine(
        @NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding
    ) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "com.qingcheng.ipc/provider")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "writeKey" -> {
                val targetPackage = call.argument<String>("targetPackage")!!
                val key = call.argument<String>("key")!!
                val value = call.argument<String>("value")!!
                val ok = writeKey(targetPackage, key, value)
                result.success(ok)
            }
            "readKey" -> {
                val targetPackage = call.argument<String>("targetPackage")!!
                val key = call.argument<String>("key")!!
                val value = readKey(targetPackage, key)
                result.success(value)
            }
            "deleteKey" -> {
                val targetPackage = call.argument<String>("targetPackage")!!
                val key = call.argument<String>("key")!!
                val ok = deleteKey(targetPackage, key)
                result.success(ok)
            }
            "readAllKeys" -> {
                val targetPackage = call.argument<String>("targetPackage")!!
                val keys = readAllKeys(targetPackage)
                result.success(keys)
            }
            "getPackageName" -> {
                result.success(context!!.packageName)
            }
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    // ---- ContentResolver 操作 ----

    private fun uriForKey(targetPackage: String, key: String): Uri =
        Uri.parse("content://$targetPackage.ipc/ipc/$key")

    private fun writeKey(targetPackage: String, key: String, value: String): Boolean {
        return try {
            val resolver = context!!.contentResolver
            val uri = uriForKey(targetPackage, key)
            val values = ContentValues().apply { put("value", value) }
            resolver.insert(uri, values) != null
        } catch (e: Exception) {
            android.util.Log.e("IpcPlugin", "writeKey failed: ${e.message}")
            false
        }
    }

    private fun readKey(targetPackage: String, key: String): String? {
        return try {
            val resolver = context!!.contentResolver
            val uri = uriForKey(targetPackage, key)
            resolver.query(uri, arrayOf("value"), null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) else null
            }
        } catch (e: Exception) {
            android.util.Log.e("IpcPlugin", "readKey failed: ${e.message}")
            null
        }
    }

    private fun deleteKey(targetPackage: String, key: String): Boolean {
        return try {
            val resolver = context!!.contentResolver
            val uri = uriForKey(targetPackage, key)
            resolver.delete(uri, null, null) > 0
        } catch (e: Exception) {
            false
        }
    }

    private fun readAllKeys(targetPackage: String): Map<String, String> {
        val result = mutableMapOf<String, String>()
        return try {
            val resolver = context!!.contentResolver
            val uri = Uri.parse("content://$targetPackage.ipc/ipc/")
            resolver.query(uri, arrayOf("key", "value"), null, null, null)?.use { cursor ->
                while (cursor.moveToNext()) {
                    result[cursor.getString(0)] = cursor.getString(1)
                }
            }
            result
        } catch (e: Exception) {
            result
        }
    }
}
