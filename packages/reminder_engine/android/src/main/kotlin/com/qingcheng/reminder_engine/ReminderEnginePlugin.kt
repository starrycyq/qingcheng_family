package com.qingcheng.reminder_engine

import android.app.NotificationManager
import android.content.Context
import android.net.wifi.WifiManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// ReminderEngine Plugin - 系统级提醒能力
///
/// 标准 FlutterPlugin：由 GeneratedPluginRegistrant 自动注册，
/// 任何依赖 reminder_engine 的 app 无需手动注册。
///
/// MethodChannels:
/// - com.qingcheng.reminder_engine/wifi: disconnectWifi / reconnectWifi
/// - com.qingcheng.reminder_engine/screen: dimScreen / restoreScreen
/// - com.qingcheng.reminder_engine/dnd: enableDoNotDisturb / disableDoNotDisturb
class ReminderEnginePlugin : FlutterPlugin {
    companion object {
        private const val CHANNEL_WIFI = "com.qingcheng.reminder_engine/wifi"
        private const val CHANNEL_SCREEN = "com.qingcheng.reminder_engine/screen"
        private const val CHANNEL_DND = "com.qingcheng.reminder_engine/dnd"
    }

    private var context: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        val messenger = binding.binaryMessenger

        MethodChannel(messenger, CHANNEL_WIFI)
            .setMethodCallHandler { call, result -> handleWifi(call, result) }

        MethodChannel(messenger, CHANNEL_SCREEN)
            .setMethodCallHandler { call, result -> handleScreen(call, result) }

        MethodChannel(messenger, CHANNEL_DND)
            .setMethodCallHandler { call, result -> handleDnd(call, result) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = null
    }

    private fun ctx(): Context = context!!

    // ==================== WiFi ====================

    private fun handleWifi(call: MethodCall, result: MethodChannel.Result) {
        val context = ctx()
        when (call.method) {
            "disconnectWifi" -> {
                try {
                    val wifiManager = context.getSystemService(Context.WIFI_SERVICE) as WifiManager
                    @Suppress("DEPRECATION")
                    wifiManager.setWifiEnabled(false)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            "reconnectWifi" -> {
                try {
                    val wifiManager = context.getSystemService(Context.WIFI_SERVICE) as WifiManager
                    @Suppress("DEPRECATION")
                    wifiManager.setWifiEnabled(true)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            else -> result.notImplemented()
        }
    }

    // ==================== Screen ====================

    private fun handleScreen(call: MethodCall, result: MethodChannel.Result) {
        val context = ctx()
        when (call.method) {
            "dimScreen" -> {
                try {
                    // 通过降低屏幕亮度实现调暗
                    val resolver = context.contentResolver
                    val currentBrightness = Settings.System.getInt(resolver, Settings.System.SCREEN_BRIGHTNESS, 255)
                    // 保存当前亮度到 SharedPreferences
                    context.getSharedPreferences("reminder_engine", Context.MODE_PRIVATE)
                        .edit().putInt("saved_brightness", currentBrightness).apply()
                    // 调暗到最低
                    Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS, 10)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            "restoreScreen" -> {
                try {
                    val resolver = context.contentResolver
                    val savedBrightness = context.getSharedPreferences("reminder_engine", Context.MODE_PRIVATE)
                        .getInt("saved_brightness", 255)
                    Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS, savedBrightness)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            else -> result.notImplemented()
        }
    }

    // ==================== Do Not Disturb ====================

    private fun handleDnd(call: MethodCall, result: MethodChannel.Result) {
        val context = ctx()
        when (call.method) {
            "enableDoNotDisturb" -> {
                try {
                    val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        if (!nm.isNotificationPolicyAccessGranted) {
                            result.success(false)
                            return
                        }
                        nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            "disableDoNotDisturb" -> {
                try {
                    val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            else -> result.notImplemented()
        }
    }
}
