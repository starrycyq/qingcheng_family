package com.qingcheng.permission

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodChannel

/// WRITE_SETTINGS 权限插件
///
/// WRITE_SETTINGS 不是运行时权限，无法通过 Permission.request() 授予。
/// 必须通过 ACTION_MANAGE_WRITE_SETTINGS 打开系统专门页面授权。
class WriteSettingsPlugin : FlutterPlugin {
    companion object {
        private const val CHANNEL = "com.qingcheng.permission/writeSettings"
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        MethodChannel(binding.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "canWrite" -> {
                    try {
                        val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            Settings.System.canWrite(binding.applicationContext)
                        } else true
                        result.success(granted)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                "requestWriteSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS).apply {
                            data = Uri.parse("package:${binding.applicationContext.packageName}")
                        }
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        binding.applicationContext.startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("writeSettings", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        // 通道随引擎销毁自动清理
    }
}
