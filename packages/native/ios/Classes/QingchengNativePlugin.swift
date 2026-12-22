import Flutter
import UIKit

public class QingchengNativePlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.qingcheng.native",
            binaryMessenger: registrar.messenger()
        )
        let instance = QingchengNativePlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        // iOS 实现待开发
        result(FlutterMethodNotImplemented)
    }
}