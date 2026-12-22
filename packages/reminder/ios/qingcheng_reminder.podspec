#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint qingcheng_reminder.podspec` to validate before publishing.
#

Pod::Spec.new do |s|
  s.name             = 'qingcheng_reminder'
  s.version          = '1.0.0'
  s.summary          = '清诚家族统一提醒系统 - 权限管理、本地通知、后台调度、六大健康提醒'
  s.description      = <<-DESC
清诚家族统一提醒系统提供完整的健康提醒解决方案，包括：
- 权限管理：统一管理通知、震动、后台任务等权限
- 本地通知：支持自定义提醒声音和震动模式
- 后台调度：使用WorkManager实现可靠的后台任务调度
- 六大健康提醒：吃药、久坐、睡眠、经期、护眼、饮水提醒
DESC

  s.homepage         = 'https://github.com/qingcheng-family/qingcheng_reminder'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'QingCheng Family' => 'support@qingcheng.family' }
  s.source           = { :path => '.' }
  s.documentation_url = 'https://docs.qingcheng.family/reminder'

  # 平台版本要求
  s.platform         = :ios, '12.0'
  s.swift_version    = '5.0'

  # Flutter Framework版本
  s.static_framework = true

  # 源文件
  s.source_files = 'Classes/**/*.{h,m,swift}'
  s.public_header_files = 'Classes/**/*.h'

  # 资源文件
  s.resource_bundles = {
    'qingcheng_reminder' => ['Assets/**/*.{mp3,wav,caf,aiff}']
  }

  # 依赖库
  s.dependency 'Flutter'
  s.dependency 'SwiftLint'

  # 系统框架
  s.frameworks = [
    'Foundation',
    'UIKit',
    'UserNotifications',
    'AudioToolbox',
    'AVFoundation',
    'CoreAudio',
    'BackgroundTasks'
  ]

  # 弱引用框架
  s.weak_frameworks = [
    'Intents'
  ]

  # 编译配置
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'IPHONEOS_DEPLOYMENT_TARGET' => '12.0',
    'ENABLE_BITCODE' => 'NO',
    'SWIFT_OBJC_BRIDGING_HEADER' => 'Classes/QingChengReminder-Bridging-Header.h',
    'SWIFT_VERSION' => '5.0'
  }

  # 用户配置
  s.user_target_xcconfig = {
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'IPHONEOS_DEPLOYMENT_TARGET' => '12.0'
  }

  # 后台模式配置
  s.info_plist = {
    'UIBackgroundModes' => [
      'fetch',
      'processing',
      'remote-notification',
      'audio'
    ],
    'BGTaskSchedulerPermittedIdentifiers' => [
      'com.qingcheng.family.reminder.task.medicine',
      'com.qingcheng.family.reminder.task.sit',
      'com.qingcheng.family.reminder.task.sleep',
      'com.qingcheng.family.reminder.task.period',
      'com.qingcheng.family.reminder.task.eye',
      'com.qingcheng.family.reminder.task.water'
    ],
    'UIApplicationMinimumFetchInterval' => '900'
  }

  # 测试配置
  s.test_spec 'Tests' do |test_spec|
    test_spec.source_files = 'Tests/**/*.{swift,m}'
    test_spec.dependency 'Nimble'
    test_spec.dependency 'Quick'
  end

end