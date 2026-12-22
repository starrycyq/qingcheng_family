package com.qingcheng.engine_bridge

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class EngineBridgePlugin : MethodCallHandler {
    companion object {
        private const val TAG = "EngineBridge"
        private const val CHANNEL_NAME = "com.qingcheng.engine_bridge"
        private const val CALLBACK_CHANNEL = "com.qingcheng.engine_bridge_callback"
        private const val ENGINE_ID = "qingcheng_shared_engine"
        private const val HOST_APP_ID = "com.qingcheng.brain"

        @Volatile
        private var instance: EngineBridgePlugin? = null

        private var flutterEngine: FlutterEngine? = null
        private var hostActivity: Activity? = null
        private var isHost = false
        private var callbackChannel: MethodChannel? = null
        private var appContext: Context? = null

        @JvmStatic
        fun registerWith(messenger: io.flutter.plugin.common.BinaryMessenger, context: Context) {
            val channel = MethodChannel(messenger, CHANNEL_NAME)
            instance = EngineBridgePlugin()
            instance?.context = context
            channel.setMethodCallHandler(instance)

            callbackChannel = MethodChannel(messenger, CALLBACK_CHANNEL)
            appContext = context
        }

        @JvmStatic
        fun registerAsHost(activity: Activity, engine: FlutterEngine) {
            isHost = true
            hostActivity = activity
            flutterEngine = engine

            FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
            Log.d(TAG, "Registered as Engine host")
        }

        @JvmStatic
        fun getSharedEngine(): FlutterEngine? {
            return FlutterEngineCache.getInstance().get(ENGINE_ID) ?: flutterEngine
        }

        @JvmStatic
        fun isHostApp(): Boolean = isHost

        @JvmStatic
        fun isEngineAvailable(): Boolean {
            return FlutterEngineCache.getInstance().contains(ENGINE_ID) || flutterEngine != null
        }
    }

    private var context: Context? = null

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initialize" -> handleInitialize(call, result)
            "isEngineAvailable" -> handleIsEngineAvailable(result)
            "registerAsHost" -> handleRegisterAsHost(result)
            "getHostInfo" -> handleGetHostInfo(result)
            "requestAiPage" -> handleRequestAiPage(call, result)
            "closeAiPage" -> handleCloseAiPage(result)
            else -> result.notImplemented()
        }
    }

    private fun handleInitialize(call: MethodCall, result: Result) {
        val asHost = call.argument<Boolean>("asHost") ?: false
        val appId = call.argument<String>("appId")

        if (asHost) {
            isHost = true
            Log.d(TAG, "Initialized as host with appId: $appId")
        }

        result.success(mapOf(
            "isHost" to isHost,
            "hostAppId" to if (isHost) appId else HOST_APP_ID
        ))
    }

    private fun handleIsEngineAvailable(result: Result) {
        val available = isEngineAvailable()
        Log.d(TAG, "Engine available: $available")
        result.success(available)
    }

    private fun handleRegisterAsHost(result: Result) {
        if (hostActivity != null && flutterEngine != null) {
            result.success(true)
        } else {
            Log.w(TAG, "No activity or engine available to register as host")
            result.success(false)
        }
    }

    private fun handleGetHostInfo(result: Result) {
        if (isEngineAvailable()) {
            result.success(mapOf(
                "hostAppId" to HOST_APP_ID,
                "isHost" to isHost,
                "engineId" to ENGINE_ID
            ))
        } else {
            result.success(null)
        }
    }

    private fun handleRequestAiPage(call: MethodCall, result: Result) {
        val sourceAppId = call.argument<String>("sourceAppId") ?: ""
        val mode = call.argument<String>("mode")
        val contextStr = call.argument<String>("context")

        Log.d(TAG, "Requesting AI page from: $sourceAppId, mode: $mode")

        notifyPageReady(sourceAppId, mode, contextStr)
        result.success(true)
    }

    private fun handleCloseAiPage(result: Result) {
        callbackChannel?.invokeMethod("onPageClosed", null)
        result.success(null)
    }

    private fun notifyPageReady(sourceAppId: String?, mode: String?, context: String?) {
        callbackChannel?.invokeMethod("onPageReady", mapOf(
            "sourceAppId" to sourceAppId,
            "mode" to mode,
            "context" to context
        ))
    }

    private fun isAppInstalled(packageName: String): Boolean {
        val ctx = context ?: return false
        return try {
            val pm = ctx.packageManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(packageName, 0)
            }
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }
}
