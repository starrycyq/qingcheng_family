import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/role_state.dart';
import '../state/student_state.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final roleState = context.watch<RoleState>();
    final state = context.watch<StudentState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.person,
                title: '我的',
                subtitle: '学生模式',
              ),
            ),

            // 角色切换卡片
            SliverToBoxAdapter(child: _buildRoleSwitch(roleState, theme, context)),

            // 学习数据
            SliverToBoxAdapter(child: _buildSectionTitle('学习数据', Icons.bar_chart, theme)),
            SliverToBoxAdapter(child: _buildDataOverview(state, theme)),

            // 学习评估
            SliverToBoxAdapter(child: _buildSectionTitle('学习评估', Icons.assignment, theme)),
            SliverToBoxAdapter(child: _buildLearningAssessment(state, theme, context)),

            // 设置
            SliverToBoxAdapter(child: _buildSectionTitle('设置', Icons.settings, theme)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _settingsTile(Icons.notifications, '提醒设置', '课程提醒与通知', theme, () {}),
                  _settingsTile(Icons.bookmark, '收藏的笔记', '查看课堂笔记', theme, () {}),
                  _settingsTile(Icons.help, '帮助与反馈', '常见问题', theme, () {}),
                ]),
              ),
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSwitch(RoleState roleState, QThemeData theme, BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [theme.secondaryColor, theme.primaryColor]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: theme.secondaryColor.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.swap_horiz, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('当前角色', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Text(roleState.roleLabel, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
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
                          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('确定'))],
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Text('切换', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '轻触切换为老师模式，管理学生与课程',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDataOverview(StudentState state, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
      child: Column(
        children: [
          _dataRow('已完成课程', '${state.totalSessions} 节', theme),
          _dataRow('累计付费', '¥${state.totalPaid.toInt()}', theme),
          _dataRow('待完成作业', '${state.pendingHomeworks.length} 项', theme),
        ],
      ),
    );
  }

  Widget _buildLearningAssessment(StudentState state, QThemeData theme, BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _assessmentField(context, '学习目标', state.learningGoal, Icons.flag, theme, state),
          const SizedBox(height: 8),
          _assessmentField(context, '强项', state.strengths, Icons.thumb_up, theme, state),
          const SizedBox(height: 8),
          _assessmentField(context, '弱项', state.weaknesses, Icons.trending_down, theme, state),
        ],
      ),
    );
  }

  Widget _assessmentField(BuildContext context, String label, String? value, IconData icon, QThemeData theme, StudentState state) {
    return GestureDetector(
      onTap: () {
        final ctrl = TextEditingController(text: value ?? '');
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(label),
            content: TextField(controller: ctrl, maxLines: 3, decoration: InputDecoration(hintText: '输入$label...')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
              TextButton(
                onPressed: () {
                  final newVal = ctrl.text.trim();
                  switch (label) {
                    case '学习目标':
                      state.setLearningGoal(newVal);
                    case '强项':
                      state.setStrengths(newVal);
                    case '弱项':
                      state.setWeaknesses(newVal);
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('保存'),
              ),
            ],
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: theme.textHint),
          const SizedBox(width: 8),
          Text('$label: ', style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary, fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(
              value != null && value.isNotEmpty ? value : '未设置',
              style: TextStyle(
                color: value != null && value.isNotEmpty ? theme.textPrimary : theme.textHint,
                fontSize: 13,
                fontWeight: value != null && value.isNotEmpty ? FontWeight.w400 : FontWeight.w300,
              ),
            ),
          ),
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
          Text(label, style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
          Text(value, style: QTextStyles.titleMedium.copyWith(color: theme.primaryColor, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _settingsTile(IconData icon, String title, String subtitle, QThemeData theme, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 20, color: theme.primaryColor),
      ),
      title: Text(title, style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
      trailing: Icon(Icons.chevron_right, color: theme.textHint, size: 20),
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
          Text(title, style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
