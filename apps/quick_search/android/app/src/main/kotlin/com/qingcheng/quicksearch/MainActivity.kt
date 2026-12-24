package com.qingcheng.quicksearch
import io.flutter.embedding.engine.FlutterEngine
import com.qingcheng.ipc.IpcPlugin

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(IpcPlugin())
    }
}