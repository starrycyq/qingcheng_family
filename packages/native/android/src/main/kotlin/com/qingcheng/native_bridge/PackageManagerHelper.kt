package com.qingcheng.native_bridge

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.MethodChannel.Result
import java.io.File

@Suppress("DEPRECATION")
class PackageManagerHelper(private val context: Context) {

    fun getInstalledApps(result: Result) {
        try {
            val pm = context.packageManager
            val packages = pm.getInstalledPackages(PackageManager.GET_META_DATA)

            val apps = packages.map { pi ->
                val appInfo = pi.applicationInfo ?: return@map null
                val appDir = File(appInfo.sourceDir ?: "")
                val dataDir = File(appInfo.dataDir ?: "")

                mapOf(
                    "name" to (appInfo.loadLabel(pm).toString()),
                    "packageName" to pi.packageName,
                    "versionCode" to pi.versionCode,
                    "versionName" to (pi.versionName ?: ""),
                    "sizeBytes" to appDir.length(),
                    "cacheSizeBytes" to getCacheSize(pi.packageName),
                    "dataSizeBytes" to (if (dataDir.exists()) dataDir.length() else 0L),
                    "isSystemApp" to ((appInfo.flags and android.content.pm.ApplicationInfo.FLAG_SYSTEM) != 0),
                )
            }.filterNotNull()

            result.success(apps)
        } catch (e: Exception) {
            result.error("GET_APPS_ERROR", e.message, null)
        }
    }

    fun isAppInstalled(packageName: String): Boolean {
        return try {
            val pm = context.packageManager
            pm.getPackageInfo(packageName, 0)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun getCacheSize(packageName: String): Long {
        val cacheDir = File("/data/data/$packageName/cache")
        return if (cacheDir.exists()) getDirSize(cacheDir) else 0L
    }

    private fun getDirSize(dir: File): Long {
        var size = 0L
        if (dir.isDirectory) {
            dir.listFiles()?.forEach { file ->
                size += if (file.isDirectory) getDirSize(file) else file.length()
            }
        }
        return size
    }
}
