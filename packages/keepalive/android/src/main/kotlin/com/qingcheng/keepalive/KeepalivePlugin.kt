package com.qingcheng.keepalive

import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Keepalive Plugin - 前台服务保活
///
/// MethodChannel: com.qingcheng.keepalive/service
/// - startForeground: 启动前台服务
/// - stopForeground: 停止前台服务
class KeepalivePlugin {
    companion object {
        private const val CHANNEL = "com.qingcheng.keepalive/service"
    }

    fun configureFlutterEngine(engine: FlutterEngine, context: Context) {
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startForeground" -> {
                        val title = call.argument<String>("title") ?: "清诚 AI"
                        val text = call.argument<String>("text") ?: "正在运行"
                        val intent = Intent(context, KeepaliveService::class.java).apply {
                            putExtra("title", title)
                            putExtra("text", text)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            context.startForegroundService(intent)
                        } else {
                            context.startService(intent)
                        }
                        result.success(true)
                    }
                    "stopForeground" -> {
                        val intent = Intent(context, KeepaliveService::class.java)
                        context.stopService(intent)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
