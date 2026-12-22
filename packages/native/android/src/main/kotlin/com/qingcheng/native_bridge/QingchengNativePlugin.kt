package com.qingcheng.native_bridge

import android.content.Context
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class QingchengNativePlugin : FlutterPlugin, MethodCallHandler {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    private val systemInfoManager by lazy { SystemInfoManager(context) }
    private val packageManagerHelper by lazy { PackageManagerHelper(context) }
    private val storageCleaner by lazy { StorageCleaner(context) }
    private val systemActions by lazy { SystemActions(context) }

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "com.qingcheng.native")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "getSystemInfo" -> systemInfoManager.getSystemInfo(result)
            "getInstalledApps" -> packageManagerHelper.getInstalledApps(result)
            "isAppInstalled" -> {
                val pkg = call.argument<String>("packageName") ?: ""
                result.success(packageManagerHelper.isAppInstalled(pkg))
            }
            "cleanCache" -> storageCleaner.cleanCache(result)
            "scanLargeFiles" -> storageCleaner.scanLargeFiles(result)
            "deleteFiles" -> {
                val paths = call.argument<List<String>>("paths") ?: emptyList()
                result.success(storageCleaner.deleteFiles(paths))
            }
            "scanDuplicates" -> storageCleaner.scanDuplicates(result)
            "cleanTempFiles" -> storageCleaner.cleanTempFiles(result)
            "getStorageOverview" -> storageCleaner.getStorageOverview(result)
            "openSettings" -> result.success(systemActions.openSettings())
            "openAppDetails" -> {
                val pkg = call.argument<String>("packageName") ?: ""
                result.success(systemActions.openAppDetails(pkg))
            }
            "openWifiSettings" -> result.success(systemActions.openWifiSettings())
            "openBluetoothSettings" -> result.success(systemActions.openBluetoothSettings())
            "openDisplaySettings" -> result.success(systemActions.openDisplaySettings())
            "openDevelopmentSettings" -> result.success(systemActions.openDevelopmentSettings())
            "openAccessibilitySettings" -> result.success(systemActions.openAccessibilitySettings())
            "openNotificationSettings" -> {
                val pkg = call.argument<String>("packageName")
                result.success(systemActions.openNotificationSettings(pkg))
            }
            "openStorageSettings" -> result.success(systemActions.openStorageSettings())
            "openBatterySettings" -> result.success(systemActions.openBatterySettings())
            "openAppPermissions" -> {
                val pkg = call.argument<String>("packageName") ?: ""
                result.success(systemActions.openAppPermissions(pkg))
            }
            "openInstallUnknownApps" -> result.success(systemActions.openInstallUnknownApps())
            "openDeepLink" -> {
                val uri = call.argument<String>("uri") ?: ""
                result.success(systemActions.openDeepLink(uri))
            }
            "openSettingAction" -> {
                val action = call.argument<String>("action") ?: ""
                result.success(systemActions.openSettingAction(action))
            }
            else -> result.notImplemented()
        }
    }
}