package com.qingcheng.brain

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.qingcheng.engine_bridge.EngineBridgePlugin
import com.qingcheng.ipc.IpcPlugin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EngineBridgePlugin.registerAsHost(this, flutterEngine)
        flutterEngine.plugins.add(IpcPlugin())
    }
}
