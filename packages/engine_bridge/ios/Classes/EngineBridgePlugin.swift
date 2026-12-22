import Flutter
import UIKit

public class EngineBridgePlugin: NSObject, FlutterPlugin {
    private static var isHost: Bool = false
    private static var hostAppId: String? = nil
    private static var callbackChannel: FlutterMethodChannel? = nil
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "com.qingcheng.engine_bridge", binaryMessenger: registrar.messenger())
        let instance = EngineBridgePlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        callbackChannel = FlutterMethodChannel(name: "com.qingcheng.engine_bridge_callback", binaryMessenger: registrar.messenger())
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "initialize":
            handleInitialize(call: call, result: result)
        case "isEngineAvailable":
            result(true)
        case "registerAsHost":
            EngineBridgePlugin.isHost = true
            result(true)
        case "getHostInfo":
            result([
                "hostAppId": "com.qingcheng.brain",
                "isHost": EngineBridgePlugin.isHost
            ])
        case "requestAiPage":
            handleRequestAiPage(call: call, result: result)
        case "closeAiPage":
            EngineBridgePlugin.callbackChannel?.invokeMethod("onPageClosed", arguments: nil)
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func handleInitialize(call: FlutterMethodCall, result: FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(["isHost": false, "hostAppId": nil])
            return
        }
        
        let asHost = args["asHost"] as? Bool ?? false
        let appId = args["appId"] as? String
        
        if asHost {
            EngineBridgePlugin.isHost = true
            EngineBridgePlugin.hostAppId = appId
        }
        
        result([
            "isHost": EngineBridgePlugin.isHost,
            "hostAppId": EngineBridgePlugin.isHost ? appId : "com.qingcheng.brain"
        ])
    }
    
    private func handleRequestAiPage(call: FlutterMethodCall, result: FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(true)
            return
        }
        
        let sourceAppId = args["sourceAppId"] as? String
        let mode = args["mode"] as? String
        let context = args["context"] as? String
        
        EngineBridgePlugin.callbackChannel?.invokeMethod("onPageReady", arguments: [
            "sourceAppId": sourceAppId,
            "mode": mode,
            "context": context
        ])
        
        result(true)
    }
}
