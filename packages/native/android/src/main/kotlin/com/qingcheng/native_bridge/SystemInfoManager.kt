package com.qingcheng.native_bridge

import android.content.Context
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.app.ActivityManager
import io.flutter.plugin.common.MethodChannel.Result

@Suppress("DEPRECATION")
class SystemInfoManager(private val context: Context) {

    fun getSystemInfo(result: Result) {
        try {
            result.success(mapOf(
                "memoryPercent" to getMemoryPercent(),
                "storagePercent" to getStoragePercent(),
                "batteryLevel" to getBatteryLevel(),
                "appCount" to getAppCount(),
                "deviceModel" to Build.MODEL,
                "androidVersion" to Build.VERSION.RELEASE,
                "isCharging" to isCharging(),
            ))
        } catch (e: Exception) {
            result.error("SYSTEM_INFO_ERROR", e.message, null)
        }
    }

    private fun getMemoryPercent(): Double {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memInfo)

        val totalMem = memInfo.totalMem
        val availMem = memInfo.availMem
        val usedMem = totalMem - availMem

        return (usedMem.toDouble() / totalMem.toDouble()) * 100.0
    }

    private fun getStoragePercent(): Double {
        val stat = StatFs(Environment.getDataDirectory().path)
        val totalBytes = stat.blockCountLong * stat.blockSizeLong
        val freeBytes = stat.availableBlocksLong * stat.blockSizeLong
        val usedBytes = totalBytes - freeBytes
        return (usedBytes.toDouble() / totalBytes.toDouble()) * 100.0
    }

    private fun getBatteryLevel(): Int {
        val batteryManager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }

    private fun isCharging(): Boolean {
        val batteryManager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val status = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_STATUS)
        return status == BatteryManager.BATTERY_STATUS_CHARGING ||
               status == BatteryManager.BATTERY_STATUS_FULL
    }

    private fun getAppCount(): Int {
        val pm = context.packageManager
        return pm.getInstalledPackages(0).size
    }
}
