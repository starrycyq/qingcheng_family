package com.qingcheng.probe

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.qingcheng.ipc.IpcPlugin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // IPC 插件（跨进程 ContentProvider 通道）
        flutterEngine.plugins.add(IpcPlugin())

        // ReminderEnginePlugin 由 GeneratedPluginRegistrant 自动注册（标准 FlutterPlugin）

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

        // 系统能力通道：亮度读取/设置 + 系统铃声库查询
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.qingcheng.probe/system")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // 读当前系统亮度（0-255）
                    "getBrightness" -> {
                        try {
                            val b = Settings.System.getInt(contentResolver, Settings.System.SCREEN_BRIGHTNESS)
                            result.success(b)
                        } catch (e: Exception) {
                            result.error("brightness", e.message, null)
                        }
                    }
                    // 直接设置亮度（不经过 reminder_engine，验证底层通路）
                    // 和 dimScreen 一样：先切手动模式（自动模式下写亮度无效）
                    "setBrightness" -> {
                        try {
                            val v = call.argument<Int>("value") ?: 100
                            val resolver = contentResolver
                            val currentMode = Settings.System.getInt(
                                resolver, Settings.System.SCREEN_BRIGHTNESS_MODE,
                                Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC,
                            )
                            val prefs = getSharedPreferences("probe_brightness", Context.MODE_PRIVATE).edit()
                            prefs.putInt("saved_brightness", Settings.System.getInt(resolver, Settings.System.SCREEN_BRIGHTNESS, 255))
                                .putInt("saved_brightness_mode", currentMode)
                                .apply()
                            if (currentMode == Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC) {
                                Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS_MODE, Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL)
                            }
                            Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS, v)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("brightness", e.message, null)
                        }
                    }
                    // 恢复亮度+模式（setBrightness 切了手动模式，需要还原）
                    "restoreBrightness" -> {
                        try {
                            val resolver = contentResolver
                            val prefs = getSharedPreferences("probe_brightness", Context.MODE_PRIVATE)
                            val savedBrightness = prefs.getInt("saved_brightness", 255)
                            val savedMode = prefs.getInt("saved_brightness_mode", Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC)
                            Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS, savedBrightness)
                            Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS_MODE, savedMode)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("brightness", e.message, null)
                        }
                    }
                    // 系统铃声库查询（MediaStore：通知/铃声/闹钟分类）
                    "queryRingtones" -> {
                        try {
                            val type = call.argument<Int>("type") ?: 1
                            val isFlag = when (type) {
                                1 -> MediaStore.Audio.Media.IS_NOTIFICATION
                                2 -> MediaStore.Audio.Media.IS_RINGTONE
                                else -> MediaStore.Audio.Media.IS_ALARM
                            }
                            val cursor = contentResolver.query(
                                MediaStore.Audio.Media.INTERNAL_CONTENT_URI,
                                arrayOf(MediaStore.Audio.Media.TITLE, "_id"),
                                "$isFlag=1", null, null,
                            )
                            val list = mutableListOf<Map<String, Any?>>()
                            cursor?.use {
                                val nameIdx = it.getColumnIndex(MediaStore.Audio.Media.TITLE)
                                while (it.moveToNext()) {
                                    list.add(mapOf("name" to it.getString(nameIdx)))
                                }
                            }
                            cursor?.close()
                            result.success(list)
                        } catch (e: Exception) {
                            result.error("ringtones", e.message, null)
                        }
                    }
                    // 前台服务定时提醒（服务进程内 Handler 计时，华为冻结不了前台服务）
                    "scheduleInForeground" -> {
                        try {
                            val delayMs = call.argument<Int>("delayMs") ?: 5000
                            val title = call.argument<String>("title") ?: "探针前台定时提醒"
                            val body = call.argument<String>("body") ?: "前台服务驱动触发"
                            startKeepaliveService("清诚探针", "前台定时器运行中")
                            val intent = Intent(this, KeepaliveService::class.java).apply {
                                putExtra("scheduleTitle", title)
                                putExtra("scheduleBody", body)
                                putExtra("delayMs", delayMs)
                            }
                            startService(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("schedule", e.message, null)
                        }
                    }
                    // 电池优化白名单页面（标准 Android：代码直接打开，不用用户翻设置）
                    "openBatteryOptimization" -> {
                        try {
                            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("battery", e.message, null)
                        }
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

        // 前台服务定时器：华为冻结不了前台服务，Handler 计时后直接发通知
        val scheduleTitle = intent?.getStringExtra("scheduleTitle")
        if (scheduleTitle != null) {
            val delayMs = intent.getIntExtra("delayMs", 5000)
            val body = intent.getStringExtra("scheduleBody") ?: ""
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                showScheduledNotification(scheduleTitle, body)
            }, delayMs.toLong())
        }
        return START_STICKY
    }

    private fun showScheduledNotification(title: String, body: String) {
        try {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            // 专用高重要性渠道：不能复用 keepalive 的 LOW 渠道（静默无声音震动横幅）
            val channelId = "scheduled_reminder_channel"
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = NotificationChannel(
                    channelId, "定时提醒", NotificationManager.IMPORTANCE_HIGH,
                ).apply { description = "定时提醒通知（声音+震动+横幅）" }
                manager.createNotificationChannel(channel)
            }
            val notification = NotificationCompat.Builder(this, channelId)
                .setContentTitle(title)
                .setContentText(body)
                .setSmallIcon(android.R.drawable.ic_media_play)
                .setDefaults(Notification.DEFAULT_ALL) // 声音+震动+灯光
                .setPriority(NotificationCompat.PRIORITY_HIGH) // 横幅弹出
                .setAutoCancel(true)
                .build()
            manager.notify(7777, notification)
        } catch (e: Exception) {
            // 忽略
        }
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
