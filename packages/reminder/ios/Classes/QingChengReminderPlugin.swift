import Flutter
import UIKit
import UserNotifications
import BackgroundTasks

/// 清诚提醒插件主入口
///
/// 提供统一的提醒服务接口，支持六大健康提醒：
/// - 吃药提醒
/// - 久坐提醒
/// - 睡眠提醒
/// - 经期提醒
/// - 护眼提醒
/// - 饮水提醒
public class QingChengReminderPlugin: NSObject, FlutterPlugin {
    
    // MARK: - Properties
    
    private var channel: FlutterMethodChannel?
    private var registrar: FlutterPluginRegistrar?
    
    // MARK: - Plugin Registration
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "qingcheng_reminder",
            binaryMessenger: registrar.messenger()
        )
        
        let instance = QingChengReminderPlugin()
        instance.channel = channel
        instance.registrar = registrar
        
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    // MARK: - Method Call Handler
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getPlatformVersion":
            let version = UIDevice.current.systemVersion
            result("iOS \(version)")
            
        case "initialize":
            initialize { success in
                result(success)
            }
            
        case "requestPermissions":
            requestPermissions { granted in
                result(granted)
            }
            
        case "scheduleReminder":
            if let args = call.arguments as? [String: Any] {
                scheduleReminder(args: args) { success in
                    result(success)
                }
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            }
            
        case "cancelReminder":
            if let reminderId = call.arguments as? String {
                cancelReminder(reminderId: reminderId) { success in
                    result(success)
                }
            } else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid reminder ID", details: nil))
            }
            
        case "getAllReminders":
            getAllReminders { reminders in
                result(reminders)
            }
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - Initialization
    
    private func initialize(completion: @escaping (Bool) -> Void) {
        // 配置后台任务
        configureBackgroundTasks()
        completion(true)
    }
    
    // MARK: - Permissions
    
    private func requestPermissions(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge, .vibration]
        ) { granted, error in
            if let error = error {
                print("权限请求失败: \(error.localizedDescription)")
                completion(false)
            } else {
                completion(granted)
            }
        }
    }
    
    // MARK: - Reminder Operations
    
    private func scheduleReminder(args: [String: Any], completion: @escaping (Bool) -> Void) {
        guard let reminderId = args["id"] as? String,
              let title = args["title"] as? String,
              let body = args["body"] as? String,
              let triggerTime = args["triggerTime"] as? Int64 else {
            completion(false)
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = UNNotificationSound.default
        
        // 设置提醒标识符
        content.userInfo = ["reminderId": reminderId]
        
        // 创建触发器
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(triggerTime),
            repeats: false
        )
        
        // 创建请求
        let request = UNNotificationRequest(
            identifier: reminderId,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("调度提醒失败: \(error.localizedDescription)")
                completion(false)
            } else {
                completion(true)
            }
        }
    }
    
    private func cancelReminder(reminderId: String, completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [reminderId]
        )
        completion(true)
    }
    
    private func getAllReminders(completion: @escaping ([[String: Any]]?) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let reminders = requests.map { request -> [String: Any] in
                return [
                    "id": request.identifier,
                    "title": request.content.title,
                    "body": request.content.body
                ]
            }
            completion(reminders)
        }
    }
    
    // MARK: - Background Tasks
    
    private func configureBackgroundTasks() {
        // 注册后台任务
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.qingcheng.family.reminder.refresh",
            using: nil
        ) { task in
            self.handleBackgroundRefresh(task: task as! BGAppRefreshTask)
        }
        
        // 注册各类型提醒任务
        let taskIdentifiers = [
            "com.qingcheng.family.reminder.task.medicine",
            "com.qingcheng.family.reminder.task.sit",
            "com.qingcheng.family.reminder.task.sleep",
            "com.qingcheng.family.reminder.task.period",
            "com.qingcheng.family.reminder.task.eye",
            "com.qingcheng.family.reminder.task.water"
        ]
        
        for identifier in taskIdentifiers {
            BGTaskScheduler.shared.register(
                forTaskWithIdentifier: identifier,
                using: nil
            ) { task in
                self.handleBackgroundTask(task: task as! BGProcessingTask)
            }
        }
    }
    
    private func handleBackgroundRefresh(task: BGAppRefreshTask) {
        // 安排下一次刷新
        scheduleBackgroundRefresh()
        
        // 执行刷新任务
        // TODO: 实现后台刷新逻辑
        
        task.setTaskCompleted(success: true)
    }
    
    private func handleBackgroundTask(task: BGProcessingTask) {
        // 执行提醒任务
        // TODO: 实现后台提醒逻辑
        
        task.setTaskCompleted(success: true)
    }
    
    private func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(
            identifier: "com.qingcheng.family.reminder.refresh"
        )
        request.earliestBeginDate = Date(timeIntervalSinceNow: 900) // 15分钟
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("无法调度后台刷新: \(error.localizedDescription)")
        }
    }
}