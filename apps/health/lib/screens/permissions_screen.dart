import 'package:flutter/material.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import 'package:permission_handler/permission_handler.dart';
import '../main.dart';

/// 权限请求界面
///
/// 用于引导用户授权提醒系统所需的各种权限
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  // 权限状态
  Map<String, PermissionStatus> _permissionsStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  // 检查当前权限状态
  Future<void> _checkPermissions() async {
    setState(() => _isLoading = true);

    final status = await ReminderPermissions.instance.checkAllPermissions();
    setState(() {
      _permissionsStatus = status;
      _isLoading = false;
    });
  }

  // 请求所有权限
  Future<void> _requestAllPermissions() async {
    setState(() => _isLoading = true);

    final granted = await ReminderPermissions.instance.requestAllPermissions();

    if (granted) {
      // 权限已授予，跳转到主页面
      _navigateToMainApp();
    } else {
      // 权限被拒绝，重新检查状态
      await _checkPermissions();
      _showPermissionDeniedDialog();
    }
  }

  // 显示权限被拒绝的对话框
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('权限不足'),
        content: const Text('部分权限被拒绝，提醒功能可能无法正常工作。\n您可以前往系统设置手动授权。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('稍后再说'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _openAppSettings();
            },
            child: const Text('前往设置'),
          ),
        ],
      ),
    );
  }

  // 打开应用设置
  Future<void> _openAppSettings() async {
    await openAppSettings();
  }

  // 跳转到主页面
  void _navigateToMainApp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const QingChengHealthApp()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),

                    // 标题
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: theme.gradient,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: const Icon(
                              Icons.notifications_active,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            '需要您的授权',
                            style: QTextStyles.headlineMedium.copyWith(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '为了正常使用提醒功能，请授予以下权限',
                            style: QTextStyles.bodyMedium.copyWith(
                              color: theme.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // 权限列表
                    _buildPermissionItem(
                      icon: Icons.notifications,
                      title: '通知权限',
                      description: '用于发送各类健康提醒通知',
                      status: _permissionsStatus['notification'],
                      color: theme.primaryColor,
                      theme: theme,
                    ),

                    const SizedBox(height: 16),

                    _buildPermissionItem(
                      icon: Icons.alarm,
                      title: '精确闹钟权限',
                      description: '用于在指定时间准确触发提醒',
                      status: _permissionsStatus['exactAlarm'],
                      color: theme.secondaryColor,
                      theme: theme,
                    ),

                    const SizedBox(height: 16),

                    _buildPermissionItem(
                      icon: Icons.vibration,
                      title: '震动权限',
                      description: '用于提醒时震动提示',
                      status: _permissionsStatus['vibration'],
                      color: theme.warningColor,
                      theme: theme,
                    ),

                    const SizedBox(height: 16),

                    _buildPermissionItem(
                      icon: Icons.battery_saver,
                      title: '忽略电池优化',
                      description: '确保后台提醒任务正常运行',
                      status: _permissionsStatus['ignoreBatteryOptimization'],
                      color: theme.infoColor,
                      theme: theme,
                      isOptional: true,
                    ),

                    const Spacer(),

                    // 授权按钮
                    QGradientButton(
                      onPressed: _requestAllPermissions,
                      label: '授权',
                      icon: Icons.check_circle,
                    ),

                    const SizedBox(height: 12),

                    // 跳过按钮（仅允许基本功能）
                    Center(
                      child: QTextButton(
                        label: '暂不授权',
                        onPressed: _navigateToMainApp,
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPermissionItem({
    required IconData icon,
    required String title,
    required String description,
    required PermissionStatus? status,
    required Color color,
    required QThemeData theme,
    bool isOptional = false,
  }) {
    final isGranted = status?.isGranted ?? false;
    final statusText = ReminderPermissions.instance.getPermissionStatusDescription(status ?? PermissionStatus.denied);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isGranted
              ? theme.successColor.withValues(alpha: 0.3)
              : theme.textHint.withValues(alpha: 0.15),
        ),
        boxShadow: theme.shadows,
      ),
      child: Row(
        children: [
          // 图标
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),

          const SizedBox(width: 16),

          // 标题和描述
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: QTextStyles.titleSmall.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isOptional) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.textHint.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '可选',
                          style: QTextStyles.labelSmall.copyWith(
                            color: theme.textHint,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: QTextStyles.bodySmall.copyWith(
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // 状态
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isGranted
                  ? theme.successColor.withValues(alpha: 0.1)
                  : theme.textHint.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusText,
              style: QTextStyles.labelSmall.copyWith(
                color: isGranted ? theme.successColor : theme.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}