Pod::Spec.new do |s|
  s.name             = 'qingcheng_engine_bridge'
  s.version          = '0.0.1'
  s.summary          = '清诚家族跨应用 FlutterEngine 共享桥接插件'
  s.description      = <<-DESC
清诚家族跨应用 FlutterEngine 共享桥接插件，实现真正的动态页面加载效果。
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '12.0'
  s.swift_version    = '5.0'
end
