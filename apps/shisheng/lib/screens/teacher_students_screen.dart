import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:uuid/uuid.dart';
import '../state/teacher_state.dart';
import '../models/models.dart';
import 'teacher_plan_screen.dart';

class TeacherStudentsScreen extends StatelessWidget {
  const TeacherStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.people,
                title: '学生管理',
                subtitle: _buildSubtitle(context),
              ),
            ),
            // 学生列表
            SliverToBoxAdapter(child: _buildList(context, theme)),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context, theme),
    );
  }

  String _buildSubtitle(BuildContext context) {
    final state = context.watch<TeacherState>();
    return '${state.students.length} 位学生';
  }

  Widget _buildList(BuildContext context, QThemeData theme) {
    final state = context.watch<TeacherState>();

    if (state.students.isEmpty) {
      return Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: theme.shadows),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
              child: Icon(Icons.person_add_outlined, size: 40, color: theme.primaryColor),
            ),
            const SizedBox(height: 20),
            Text('暂无学生', style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('点击右下角按钮添加学生', style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: state.students.map((student) => _buildStudentCard(context, student, theme, state)).toList(),
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, Student student, QThemeData theme, TeacherState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showStudentDetail(context, student, theme, state),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [theme.primaryColor.withValues(alpha: 0.8), theme.secondaryColor.withValues(alpha: 0.6)]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(student.name.isNotEmpty ? student.name[0] : '?',
                          style: QTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(student.name, style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                child: Text(student.subject, style: QTextStyles.labelSmall.copyWith(color: theme.primaryColor)),
                              ),
                              const SizedBox(width: 8),
                              Text('¥${student.hourlyRate.toInt()}/h', style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: theme.successColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                      child: Text('${student.completedSessions}/${student.totalSessions}',
                        style: QTextStyles.labelLarge.copyWith(color: theme.successColor, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: student.progress,
                    backgroundColor: theme.surfaceColor,
                    valueColor: AlwaysStoppedAnimation(theme.primaryColor),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStudentDetail(BuildContext context, Student student, QThemeData theme, TeacherState state) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _StudentDetailPage(student: student),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, QThemeData theme) {
    return Container(
      width: 56, height: 56,
      decoration: BoxDecoration(
        gradient: theme.gradient, borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent, borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _showAddStudent(context, theme),
          child: const Icon(Icons.person_add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  void _showAddStudent(BuildContext context, QThemeData theme) {
    final nameCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final totalCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(color: theme.cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(32))),
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('添加学生', style: QTextStyles.headlineSmall.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _input('姓名', Icons.person, nameCtrl, theme),
            const SizedBox(height: 10),
            _input('科目', Icons.book, subjectCtrl, theme),
            const SizedBox(height: 10),
            _input('课时费（元/小时）', Icons.attach_money, rateCtrl, theme, TextInputType.number),
            const SizedBox(height: 10),
            _input('总课时数', Icons.schedule, totalCtrl, theme, TextInputType.number),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: QGradientButton(
                label: '添加',
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  context.read<TeacherState>().addStudent(Student(
                    id: const Uuid().v4(),
                    name: nameCtrl.text.trim(),
                    subject: subjectCtrl.text.trim(),
                    hourlyRate: double.tryParse(rateCtrl.text) ?? 0,
                    totalSessions: int.tryParse(totalCtrl.text) ?? 0,
                    enrollDate: DateTime.now(),
                  ));
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(String label, IconData icon, TextEditingController ctrl, QThemeData theme, [TextInputType? type]) {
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

/// 学生详情页
class _StudentDetailPage extends StatelessWidget {
  final Student student;
  const _StudentDetailPage({required this.student});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<TeacherState>();
    final studentSessions = state.getSessionsForStudent(student.id);
    final studentHomeworks = state.getHomeworksForStudent(student.id);
    final studentPlans = state.getPlansForStudent(student.id);
    final studentRecurring = state.getRecurringForStudent(student.id);
    final totalPaid = state.getTotalPaidForStudent(student.id);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(student.name, style: TextStyle(color: theme.textPrimary)),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 基本信息
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [theme.primaryColor.withValues(alpha: 0.8), theme.secondaryColor.withValues(alpha: 0.6)]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(child: Text(student.name[0], style: QTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700))),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(student.name, style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                            Text('${student.subject} · ¥${student.hourlyRate.toInt()}/h', style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 进度
                  Row(
                    children: [
                      Text('进度', style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: student.progress,
                            backgroundColor: theme.surfaceColor,
                            valueColor: AlwaysStoppedAnimation(theme.primaryColor),
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${student.completedSessions}/${student.totalSessions}',
                        style: QTextStyles.labelMedium.copyWith(color: theme.primaryColor, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _infoChip('剩余', '${student.remainingSessions}节', theme),
                      const SizedBox(width: 10),
                      _infoChip('已付费', '¥${totalPaid.toInt()}', theme),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 学习评估
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('学习评估', style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  _assessmentField(context, '学习目标', student.learningGoal, Icons.flag, theme, state, student),
                  const SizedBox(height: 8),
                  _assessmentField(context, '强项', student.strengths, Icons.thumb_up, theme, state, student),
                  const SizedBox(height: 8),
                  _assessmentField(context, '弱项', student.weaknesses, Icons.trending_down, theme, state, student),
                  const SizedBox(height: 8),
                  _assessmentField(context, '备注', student.note, Icons.notes, theme, state, student),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 授课计划
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book, size: 18, color: theme.primaryColor),
                      const SizedBox(width: 8),
                      Text('授课计划', style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text('${studentPlans.length} 个', style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (studentPlans.isEmpty)
                    Text('暂无授课计划，可创建系列教学方案', style: QTextStyles.bodyMedium.copyWith(color: theme.textHint))
                  else
                    ...studentPlans.map((plan) {
                      final statusColor = switch (plan.status) {
                        PlanStatus.draft => theme.textHint,
                        PlanStatus.inProgress => theme.primaryColor,
                        PlanStatus.completed => theme.successColor,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(plan.title, style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: plan.progress,
                                      backgroundColor: theme.surfaceColor,
                                      valueColor: AlwaysStoppedAnimation(statusColor),
                                      minHeight: 4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('${plan.completedUnits}/${plan.totalUnits}',
                              style: QTextStyles.labelMedium.copyWith(color: statusColor, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => TeacherPlanScreen(studentId: student.id))),
                      icon: Icon(Icons.arrow_forward, size: 16, color: theme.primaryColor),
                      label: Text('管理计划', style: QTextStyles.labelMedium.copyWith(color: theme.primaryColor)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 固定排课
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.repeat, size: 18, color: theme.primaryColor),
                      const SizedBox(width: 8),
                      Text('固定排课', style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text('${studentRecurring.length} 个', style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (studentRecurring.isEmpty)
                    Text('暂无固定排课，可在「课时」页面设置', style: QTextStyles.bodyMedium.copyWith(color: theme.textHint))
                  else
                    ...studentRecurring.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: (r.isActive ? theme.primaryColor : theme.textHint).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(r.weekdayLabel, style: QTextStyles.labelSmall.copyWith(
                              color: r.isActive ? theme.primaryColor : theme.textHint)),
                          ),
                          const SizedBox(width: 8),
                          Text('${r.timeLabel} - ${r.durationMinutes}min',
                            style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary)),
                          const Spacer(),
                          if (!r.isActive)
                            Text('已暂停', style: QTextStyles.labelSmall.copyWith(color: theme.textHint)),
                        ],
                      ),
                    )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 课程履历
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('课程履历 (${studentSessions.length})', style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (studentSessions.isEmpty)
                    Text('暂无记录', style: QTextStyles.bodyMedium.copyWith(color: theme.textHint))
                  else
                    ...studentSessions.reversed.take(5).map((s) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(Icons.menu_book, size: 16, color: theme.textHint),
                          const SizedBox(width: 8),
                          Text('${s.date.month}/${s.date.day} · ${s.durationMinutes}分钟 · ¥${s.amount.toInt()}',
                            style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary)),
                        ],
                      ),
                    )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 作业清单
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(20), boxShadow: theme.shadows),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('作业清单 (${studentHomeworks.length})', style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (studentHomeworks.isEmpty)
                    Text('暂无作业', style: QTextStyles.bodyMedium.copyWith(color: theme.textHint))
                  else
                    ...studentHomeworks.map((h) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(h.completed ? Icons.check_circle : Icons.radio_button_unchecked, size: 16,
                            color: h.completed ? theme.successColor : theme.textHint),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(h.content, style: QTextStyles.bodySmall.copyWith(
                              color: h.completed ? theme.textHint : theme.textPrimary,
                              decoration: h.completed ? TextDecoration.lineThrough : null,
                            )),
                          ),
                        ],
                      ),
                    )),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String label, String value, QThemeData theme) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: theme.surfaceColor, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(value, style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
            Text(label, style: QTextStyles.labelSmall.copyWith(color: theme.textHint)),
          ],
        ),
      ),
    );
  }

  Widget _assessmentField(BuildContext context, String label, String? value, IconData icon, QThemeData theme, TeacherState state, Student student) {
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
                  state.updateStudent(student.copyWith(
                    note: label == '备注' ? newVal : student.note,
                    strengths: label == '强项' ? newVal : student.strengths,
                    weaknesses: label == '弱项' ? newVal : student.weaknesses,
                    learningGoal: label == '学习目标' ? newVal : student.learningGoal,
                  ));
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
          Expanded(
            child: Text(value != null && value.isNotEmpty ? value : '未设置',
              style: TextStyle(
                color: value != null && value.isNotEmpty ? theme.textSecondary : theme.textHint,
                fontSize: 13,
                fontWeight: value != null && value.isNotEmpty ? FontWeight.w400 : FontWeight.w300,
              )),
          ),
        ],
      ),
    );
  }
}
