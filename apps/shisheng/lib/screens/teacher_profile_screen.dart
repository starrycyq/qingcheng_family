import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/role_state.dart';
import '../state/teacher_state.dart';
import 'subject_manage_screen.dart';

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final roleState = context.watch<RoleState>();
    final state = context.watch<TeacherState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.person,
                title: '我的',
                subtitle: '老师模式',
              ),
            ),

            // 角色切换卡片
            SliverToBoxAdapter(child: _buildRoleSwitch(roleState, theme, context)),

            // 数据概览
            SliverToBoxAdapter(
              child: _buildSectionTitle('教学数据', Icons.bar_chart, theme),
            ),
            SliverToBoxAdapter(child: _buildDataOverview(state, theme)),

            // 设置
            SliverToBoxAdapter(
              child: _buildSectionTitle('设置', Icons.settings, theme),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _settingsTile(
                    Icons.subject,
                    '科目管理',
                    '管理授课科目',
                    theme,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SubjectManageScreen(),
                      ),
                    ),
                  ),
                  _settingsTile(
                    Icons.attach_money,
                    '课时费率',
                    '当前默认 ¥${state.defaultHourlyRate.toInt()}/h',
                    theme,
                    () => _showRateDialog(context, theme, state),
                  ),
                  _settingsTile(
                    Icons.notifications,
                    '提醒设置',
                    state.reminderEnabled
                        ? '已开启 · 提前${state.reminderMinutes}分钟'
                        : '已关闭',
                    theme,
                    () => _showReminderDialog(context, theme, state),
                  ),
                  _settingsTile(
                    Icons.backup,
                    '数据备份',
                    '导出或导入教学数据',
                    theme,
                    () => _showBackupDialog(context, theme, state),
                  ),
                ]),
              ),
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSwitch(
    RoleState roleState,
    QThemeData theme,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, theme.secondaryColor],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.swap_horiz,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '当前角色',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    Text(
                      roleState.roleLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      roleState.switchRole();
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('已切换'),
                          content: Text('当前角色: ${roleState.roleLabel}'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('确定'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Text(
                        '切换',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '轻触切换为学生模式，查看学生的课程和作业视角',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataOverview(TeacherState state, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.shadows,
      ),
      child: Column(
        children: [
          _dataRow('本月收入', '¥${state.monthIncome.toInt()}', theme),
          _dataRow('本月课时', '${state.monthSessionCount} 节', theme),
          _dataRow('活跃学生', '${state.activeStudentCount} 人', theme),
          _dataRow('待完成作业', '${state.pendingHomeworks.length} 项', theme),
        ],
      ),
    );
  }

  Widget _dataRow(String label, String value, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
          Text(
            value,
            style: QTextStyles.titleMedium.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile(
    IconData icon,
    String title,
    String subtitle,
    QThemeData theme,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: theme.primaryColor),
      ),
      title: Text(
        title,
        style: QTextStyles.bodyLarge.copyWith(
          color: theme.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.textHint,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ========== 课时费率设置 ==========
  void _showRateDialog(
    BuildContext context,
    QThemeData theme,
    TeacherState state,
  ) {
    final ctrl = TextEditingController(
      text: state.defaultHourlyRate.toInt().toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '课时费率',
          style: QTextStyles.titleLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '设置默认小时费率，新建学生时自动使用',
              style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: '费率（元/小时）',
                prefixIcon: Icon(
                  Icons.attach_money,
                  color: theme.textHint,
                  size: 20,
                ),
                filled: true,
                fillColor: theme.surfaceColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消', style: TextStyle(color: theme.textHint)),
          ),
          TextButton(
            onPressed: () {
              final rate = double.tryParse(ctrl.text);
              if (rate != null && rate > 0) {
                state.setDefaultHourlyRate(rate);
              }
              Navigator.pop(ctx);
            },
            child: Text('保存', style: TextStyle(color: theme.primaryColor)),
          ),
        ],
      ),
    );
  }

  // ========== 提醒设置 ==========
  void _showReminderDialog(
    BuildContext context,
    QThemeData theme,
    TeacherState state,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final enabled = state.reminderEnabled;
          final minutes = state.reminderMinutes;
          return AlertDialog(
            title: Text(
              '提醒设置',
              style: QTextStyles.titleLarge.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: Text(
                    '开启课时提醒',
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                    ),
                  ),
                  value: enabled,
                  activeThumbColor: theme.primaryColor,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) {
                    state.setReminderEnabled(v);
                    setDialogState(() {});
                  },
                ),
                if (enabled) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '提前提醒',
                        style: QTextStyles.bodyMedium.copyWith(
                          color: theme.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Wrap(
                        spacing: 8,
                        children: [15, 30, 60].map((m) {
                          final selected = minutes == m;
                          return GestureDetector(
                            onTap: () {
                              state.setReminderMinutes(m);
                              setDialogState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? theme.primaryColor
                                    : theme.surfaceColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$m分钟',
                                style: QTextStyles.labelMedium.copyWith(
                                  color: selected
                                      ? Colors.white
                                      : theme.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('完成', style: TextStyle(color: theme.primaryColor)),
              ),
            ],
          );
        },
      ),
    );
  }

  // ========== 数据备份 ==========
  void _showBackupDialog(
    BuildContext context,
    QThemeData theme,
    TeacherState state,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '数据备份',
          style: QTextStyles.titleLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _backupOption(
              Icons.file_download_outlined,
              '导出数据',
              '保存为 JSON 文件到桌面',
              theme,
              () async {
                Navigator.pop(ctx);
                await _exportToFile(context, theme, state);
              },
            ),
            const SizedBox(height: 8),
            _backupOption(
              Icons.content_copy,
              '复制到剪贴板',
              '复制全部数据到剪贴板',
              theme,
              () {
                final data = state.exportData();
                Clipboard.setData(ClipboardData(text: data));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('数据已复制到剪贴板')),
                );
              },
            ),
            const SizedBox(height: 8),
            _backupOption(
              Icons.content_paste,
              '从剪贴板导入',
              '粘贴备份数据进行恢复',
              theme,
              () {
                Navigator.pop(ctx);
                _importFromClipboard(context, theme, state);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('关闭', style: TextStyle(color: theme.textHint)),
          ),
        ],
      ),
    );
  }

  Widget _backupOption(
    IconData icon,
    String title,
    String subtitle,
    QThemeData theme,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: theme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.textHint,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportToFile(
    BuildContext context,
    QThemeData theme,
    TeacherState state,
  ) async {
    try {
      final data = state.exportData();
      final timestamp = DateTime.now().toIso8601String().replaceAll(
        RegExp(r'[:.]'),
        '-',
      ).substring(0, 19);
      final desktopPath = '${Platform.environment['USERPROFILE']}\\Desktop';
      final file = File('$desktopPath\\shisheng_backup_$timestamp.json');
      await file.writeAsString(data);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已导出到桌面: ${file.path.split('\\').last}'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }

  Future<void> _importFromClipboard(
    BuildContext context,
    QThemeData theme,
    TeacherState state,
  ) async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text == null || data!.text!.trim().isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('剪贴板为空')),
      );
      return;
    }

    final success = await state.importData(data.text!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '数据导入成功' : '导入失败：数据格式错误'),
        ),
      );
    }
  }
}
