Pod::Spec.new do |s|
  s.name             = 'qingcheng_native'
  s.version          = '0.0.1'
  s.summary          = '清诚家族统一原生桥接层'
  s.description      = <<-DESC
清诚家族统一原生桥接层 - iOS 实现
                       DESC
  s.homepage         = 'https://qingcheng.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Qingcheng' => 'dev@qingcheng.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '11.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version    = '5.0'
end