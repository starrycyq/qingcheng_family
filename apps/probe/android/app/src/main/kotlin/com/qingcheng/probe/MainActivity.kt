package com.qingcheng.probe

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.qingcheng.ipc.IpcPlugin
import com.qingcheng.reminder_engine.ReminderEnginePlugin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // IPC 插件（跨进程 ContentProvider 通道）
        flutterEngine.plugins.add(IpcPlugin())

        // 提醒引擎插件（WiFi / 屏幕亮度 / 勿扰 三个 MethodChannel）
        ReminderEnginePlugin().configureFlutterEngine(flutterEngine, this)

        // keepalive 前台服务通道
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.qingcheng.keepalive/service")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startForeground" -> {
                        val title = call.argument<String>("title") ?: "清诚探针"
                        val text = call.argument<String>("text") ?: "正在运行"
                        startKeepaliveService(title, text)
                        result.success(true)
                    }
                    "stopForeground" -> {
                        stopKeepaliveService()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun startKeepaliveService(title: String, text: String) {
        try {
            val intent = Intent(this, KeepaliveService::class.java).apply {
                putExtra("title", title)
                putExtra("text", text)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
        } catch (e: Exception) {
            // 保活启动失败不崩溃
        }
    }

    private fun stopKeepaliveService() {
        try {
            stopService(Intent(this, KeepaliveService::class.java))
        } catch (e: Exception) {
            // 忽略
        }
    }
}

/// 前台保活服务
class KeepaliveService : Service() {
    companion object {
        private const val CHANNEL_ID = "keepalive_channel"
        private const val NOTIFICATION_ID = 9999
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val title = intent?.getStringExtra("title") ?: "清诚探针"
        val text = intent?.getStringExtra("text") ?: "正在运行"
        startForeground(NOTIFICATION_ID, buildNotification(title, text))
        return START_STICKY
    }

    override fun onBind(intent: Intent?): android.os.IBinder? = null

    private fun createNotificationChannel() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID, "保活服务", NotificationManager.IMPORTANCE_LOW,
                ).apply { description = "保持清诚探针后台运行" }
            )
        }
    }

    private fun buildNotification(title: String, text: String): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(text)
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setOngoing(true)
            .build()
    }
}
