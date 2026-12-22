import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/student_state.dart';

class StudentTeacherScreen extends StatelessWidget {
  const StudentTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<StudentState>();

    final totalSessions = state.sessions.length;
    final totalPaid = state.sessions.fold(0.0, (sum, s) => sum + s.amount);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.school,
                title: '我的老师',
                subtitle: state.teacherName.isNotEmpty
                    ? state.teacherName
                    : '请完善老师信息',
              ),
            ),

            // 老师信息卡片
            SliverToBoxAdapter(child: _buildTeacherCard(state, theme, context)),

            // 学习统计
            SliverToBoxAdapter(
              child: _buildSectionTitle('学习统计', Icons.bar_chart, theme),
            ),
            SliverToBoxAdapter(
              child: _buildStats(totalSessions, totalPaid, state, theme),
            ),

            // 老师设置
            SliverToBoxAdapter(
              child: _buildSectionTitle('老师设置', Icons.settings, theme),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _settingsTile(
                    Icons.edit,
                    '编辑老师信息',
                    '姓名、科目、课时费等',
                    theme,
                    () => _editTeacherInfo(context, theme, state),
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

  Widget _buildTeacherCard(
    StudentState state,
    QThemeData theme,
    BuildContext context,
  ) {
    final hasInfo = state.teacherName.isNotEmpty;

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
      child: hasInfo
          ? Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  child: Text(
                    state.teacherName[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  state.teacherName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.teacherSubject} · ¥${state.teacherHourlyRate.toInt()}/h',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
                if (state.teacherPhone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    state.teacherPhone,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            )
          : Column(
              children: [
                const Icon(Icons.person_add_alt, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                const Text(
                  '尚未添加老师',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '设置家教老师信息',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _editTeacherInfo(context, theme, state),
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text(
                    '立即设置',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStats(
    int totalSessions,
    double totalPaid,
    StudentState state,
    QThemeData theme,
  ) {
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
          _dataRow('已完成课程', '$totalSessions 节', theme),
          _dataRow('累计付费', '¥${totalPaid.toInt()}', theme),
          if (state.sessions.isNotEmpty)
            _dataRow('上次上课', _fmtLastSession(state), theme),
          _dataRow('待完成作业', '${state.pendingHomeworks.length} 项', theme),
        ],
      ),
    );
  }

  String _fmtLastSession(StudentState state) {
    final last = state.sessions.last;
    return '${last.date.month}/${last.date.day}';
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

  void _editTeacherInfo(
    BuildContext context,
    QThemeData theme,
    StudentState state,
  ) {
    final nameCtrl = TextEditingController(text: state.teacherName);
    final phoneCtrl = TextEditingController(text: state.teacherPhone);
    final subjectCtrl = TextEditingController(text: state.teacherSubject);
    final rateCtrl = TextEditingController(
      text: state.teacherHourlyRate > 0
          ? state.teacherHourlyRate.toInt().toString()
          : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.textHint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '编辑老师信息',
              style: QTextStyles.headlineSmall.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _input('老师姓名', Icons.person, nameCtrl, theme),
            const SizedBox(height: 10),
            _input('手机号', Icons.phone, phoneCtrl, theme, TextInputType.phone),
            const SizedBox(height: 10),
            _input('授课科目', Icons.book, subjectCtrl, theme),
            const SizedBox(height: 10),
            _input(
              '课时费（元/小时）',
              Icons.attach_money,
              rateCtrl,
              theme,
              TextInputType.number,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: QGradientButton(
                label: '保存',
                onPressed: () {
                  state.setTeacherInfo(
                    name: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    subject: subjectCtrl.text.trim(),
                    hourlyRate: double.tryParse(rateCtrl.text),
                  );
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    String label,
    IconData icon,
    TextEditingController ctrl,
    QThemeData theme, [
    TextInputType? type,
  ]) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
        prefixIcon: Icon(icon, color: theme.textHint, size: 20),
        border: InputBorder.none,
        filled: true,
        fillColor: theme.surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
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
}
