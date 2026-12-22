import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:uuid/uuid.dart';
import '../state/teacher_state.dart';
import '../models/models.dart';

/// 授课计划列表页（可按学生过滤）
class TeacherPlanScreen extends StatelessWidget {
  final String? studentId;
  const TeacherPlanScreen({super.key, this.studentId});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<TeacherState>();

    final plans = studentId != null
        ? state.getPlansForStudent(studentId!)
        : state.teachingPlans;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.menu_book,
                title: '授课计划',
                subtitle: '${plans.length} 个计划',
              ),
            ),
            if (plans.isEmpty)
              SliverToBoxAdapter(child: _buildEmpty(theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _buildPlanCard(context, plans[i], theme, state),
                    childCount: plans.length,
                  ),
                ),
              ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context, theme, state),
    );
  }

  Widget _buildEmpty(QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: theme.shadows,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.menu_book_outlined, size: 40, color: theme.primaryColor),
          ),
          const SizedBox(height: 20),
          Text('暂无授课计划',
              style: QTextStyles.titleLarge
                  .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('为每个学生设计系列教学内容\n追踪进度，分享给家长',
              textAlign: TextAlign.center,
              style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
      BuildContext context, TeachingPlan plan, QThemeData theme, TeacherState state) {
    final statusColor = switch (plan.status) {
      PlanStatus.draft => theme.textHint,
      PlanStatus.inProgress => theme.primaryColor,
      PlanStatus.completed => theme.successColor,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => _PlanDetailPage(plan: plan)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          theme.primaryColor.withValues(alpha: 0.8),
                          theme.secondaryColor.withValues(alpha: 0.6),
                        ]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.menu_book, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.title,
                              style: QTextStyles.titleMedium.copyWith(
                                  color: theme.textPrimary, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${plan.studentName} - ${plan.subject}',
                              style: QTextStyles.bodySmall
                                  .copyWith(color: theme.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(plan.status.label,
                          style: QTextStyles.labelSmall
                              .copyWith(color: statusColor, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                if (plan.description != null && plan.description!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(plan.description!,
                      style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: plan.progress,
                          backgroundColor: theme.surfaceColor,
                          valueColor: AlwaysStoppedAnimation(statusColor),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${plan.completedUnits}/${plan.totalUnits}',
                        style: QTextStyles.labelLarge
                            .copyWith(color: statusColor, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, QThemeData theme, TeacherState state) {
    return Container(
      width: 56, height: 56,
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(
          color: theme.primaryColor.withValues(alpha: 0.4),
          blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _showAddPlan(context, theme, state),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  void _showAddPlan(BuildContext context, QThemeData theme, TeacherState state) {
    if (state.students.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请先添加学生')));
      return;
    }

    String? selectedStudentId = studentId ?? state.students.first.id;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final student = state.students.firstWhere((s) => s.id == selectedStudentId);
          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('创建授课计划',
                    style: QTextStyles.headlineSmall
                        .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedStudentId,
                  decoration: const InputDecoration(labelText: '学生'),
                  items: state.students
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text('${s.name} - ${s.subject}')))
                      .toList(),
                  onChanged: studentId == null
                      ? (v) => setSheet(() => selectedStudentId = v!)
                      : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
                  decoration: InputDecoration(
                    labelText: '计划标题',
                    labelStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
                    filled: true, fillColor: theme.surfaceColor,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
                  decoration: InputDecoration(
                    labelText: '计划说明（可选）',
                    labelStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
                    filled: true, fillColor: theme.surfaceColor,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: QGradientButton(
                    label: '创建',
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) return;
                      state.addTeachingPlan(TeachingPlan(
                        id: const Uuid().v4(),
                        studentId: student.id,
                        studentName: student.name,
                        subject: student.subject,
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim().isEmpty
                            ? null : descCtrl.text.trim(),
                        createdDate: DateTime.now(),
                      ));
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 授课计划详情页
class _PlanDetailPage extends StatelessWidget {
  final TeachingPlan plan;
  const _PlanDetailPage({required this.plan});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<TeacherState>();
    // 实时获取最新的 plan（编辑后自动更新）
    final currentPlan = state.teachingPlans.firstWhere(
      (p) => p.id == plan.id,
      orElse: () => plan,
    );

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(currentPlan.title,
            style: TextStyle(color: theme.textPrimary, fontSize: 17, fontWeight: FontWeight.w600)),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareReport(context, currentPlan),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: QColors.error),
            onPressed: () => _confirmDelete(context, currentPlan, state),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 计划信息卡
            _buildPlanInfo(currentPlan, theme),
            const SizedBox(height: 16),
            // 教学单元
            _buildSectionTitle('教学单元', Icons.list_alt, theme,
                trailing: '${currentPlan.totalUnits} 个'),
            if (currentPlan.units.isEmpty)
              _buildUnitEmpty(theme)
            else
              ...currentPlan.units.asMap().entries.map((entry) =>
                  _buildUnitCard(context, entry.key + 1, entry.value, theme, state, currentPlan.id)),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: _buildAddUnitFAB(context, theme, state, currentPlan.id),
    );
  }

  Widget _buildPlanInfo(TeachingPlan plan, QThemeData theme) {
    final statusColor = switch (plan.status) {
      PlanStatus.draft => theme.textHint,
      PlanStatus.inProgress => theme.primaryColor,
      PlanStatus.completed => theme.successColor,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.shadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    theme.primaryColor.withValues(alpha: 0.8),
                    theme.secondaryColor.withValues(alpha: 0.6),
                  ]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.menu_book, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title,
                        style: QTextStyles.titleLarge
                            .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                    Text('${plan.studentName} - ${plan.subject}',
                        style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(plan.status.label,
                    style: QTextStyles.labelSmall
                        .copyWith(color: statusColor, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (plan.description != null && plan.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(plan.description!,
                style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: plan.progress,
                    backgroundColor: theme.surfaceColor,
                    valueColor: AlwaysStoppedAnimation(statusColor),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text('${plan.completedUnits}/${plan.totalUnits} 单元',
                  style: QTextStyles.labelLarge
                      .copyWith(color: statusColor, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme,
      {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(title,
              style: QTextStyles.titleMedium
                  .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
          const Spacer(),
          if (trailing != null)
            Text(trailing,
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
        ],
      ),
    );
  }

  Widget _buildUnitEmpty(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Center(
        child: Text('暂无教学单元\n点击右下角 + 添加',
            textAlign: TextAlign.center,
            style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
      ),
    );
  }

  Widget _buildUnitCard(BuildContext context, int index, TeachingUnit unit,
      QThemeData theme, TeacherState state, String planId) {
    final statusColor = switch (unit.status) {
      UnitStatus.planned => theme.textHint,
      UnitStatus.inProgress => theme.primaryColor,
      UnitStatus.completed => theme.successColor,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showEditUnit(context, unit, theme, state, planId),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('$index',
                            style: QTextStyles.labelLarge
                                .copyWith(color: statusColor, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(unit.title,
                          style: QTextStyles.bodyLarge
                              .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(unit.status.label,
                          style: QTextStyles.labelSmall
                              .copyWith(color: statusColor, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                if (unit.content != null && unit.content!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(unit.content!,
                      style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                if (unit.materials != null && unit.materials!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.book_outlined, size: 13, color: theme.textHint),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text('材料: ${unit.materials}',
                            style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
                if (unit.result != null && unit.result!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 13, color: theme.successColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text('结果: ${unit.result}',
                            style: QTextStyles.labelSmall.copyWith(color: theme.successColor),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
                if (unit.status != UnitStatus.completed)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (unit.status == UnitStatus.planned)
                          TextButton(
                            onPressed: () => state.updateUnitStatus(
                                planId, unit.id, UnitStatus.inProgress),
                            child: Text('开始',
                                style: QTextStyles.labelMedium
                                    .copyWith(color: theme.primaryColor)),
                          ),
                        if (unit.status == UnitStatus.inProgress)
                          TextButton(
                            onPressed: () => state.updateUnitStatus(
                                planId, unit.id, UnitStatus.completed),
                            child: Text('完成',
                                style: QTextStyles.labelMedium
                                    .copyWith(color: theme.successColor)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddUnitFAB(
      BuildContext context, QThemeData theme, TeacherState state, String planId) {
    return Container(
      width: 56, height: 56,
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(
          color: theme.primaryColor.withValues(alpha: 0.4),
          blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _showAddUnit(context, theme, state, planId),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  void _showAddUnit(
      BuildContext context, QThemeData theme, TeacherState state, String planId) {
    _showUnitEditor(context, theme, state, planId, null);
  }

  void _showEditUnit(BuildContext context, TeachingUnit unit,
      QThemeData theme, TeacherState state, String planId) {
    _showUnitEditor(context, theme, state, planId, unit);
  }

  void _showUnitEditor(BuildContext context, QThemeData theme,
      TeacherState state, String planId, TeachingUnit? existing) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    final materialsCtrl = TextEditingController(text: existing?.materials ?? '');
    final homeworkCtrl = TextEditingController(text: existing?.homework ?? '');
    final resultCtrl = TextEditingController(text: existing?.result ?? '');
    UnitStatus status = existing?.status ?? UnitStatus.planned;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text(existing == null ? '添加教学单元' : '编辑教学单元',
                    style: QTextStyles.headlineSmall
                        .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                _field('单元标题', titleCtrl, theme),
                const SizedBox(height: 10),
                _field('教学内容', contentCtrl, theme, maxLines: 3),
                const SizedBox(height: 10),
                _field('教学材料', materialsCtrl, theme),
                const SizedBox(height: 10),
                _field('布置作业', homeworkCtrl, theme),
                const SizedBox(height: 10),
                _field('教学结果/掌握情况', resultCtrl, theme, maxLines: 2),
                const SizedBox(height: 12),
                Text('状态', style: QTextStyles.labelMedium.copyWith(color: theme.textHint)),
                const SizedBox(height: 6),
                Row(
                  children: UnitStatus.values.map((s) {
                    final active = status == s;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setSheet(() => status = s),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? theme.primaryColor : theme.surfaceColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(s.label,
                                style: QTextStyles.bodySmall.copyWith(
                                  color: active ? Colors.white : theme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                )),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (existing != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            state.deleteTeachingUnit(planId, existing.id);
                            Navigator.pop(ctx);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18, color: QColors.error),
                          label: const Text('删除', style: TextStyle(color: QColors.error)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: QColors.error),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    if (existing != null) const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: QGradientButton(
                        label: '保存',
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty) return;
                          final unit = TeachingUnit(
                            id: existing?.id ?? const Uuid().v4(),
                            title: titleCtrl.text.trim(),
                            content: contentCtrl.text.trim().isEmpty
                                ? null : contentCtrl.text.trim(),
                            materials: materialsCtrl.text.trim().isEmpty
                                ? null : materialsCtrl.text.trim(),
                            homework: homeworkCtrl.text.trim().isEmpty
                                ? null : homeworkCtrl.text.trim(),
                            result: resultCtrl.text.trim().isEmpty
                                ? null : resultCtrl.text.trim(),
                            sortOrder: existing?.sortOrder ?? 0,
                            status: status,
                            completedDate: status == UnitStatus.completed
                                ? (existing?.completedDate ?? DateTime.now())
                                : null,
                          );
                          if (existing == null) {
                            state.addTeachingUnit(planId, unit);
                          } else {
                            state.updateTeachingUnit(planId, unit);
                          }
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, QThemeData theme,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: QTextStyles.labelMedium.copyWith(color: theme.textHint)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
          decoration: InputDecoration(
            filled: true, fillColor: theme.surfaceColor,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  void _shareReport(BuildContext context, TeachingPlan plan) {
    final report = plan.generateReport();
    Clipboard.setData(ClipboardData(text: report));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('进度报告已复制到剪贴板'),
        action: SnackBarAction(
          label: '查看',
          onPressed: () => _showReportDialog(context, plan),
        ),
      ),
    );
  }

  void _showReportDialog(BuildContext context, TeachingPlan plan) {
    final theme = QThemeProvider.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text('学习进度报告',
            style: QTextStyles.titleMedium
                .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Text(plan.generateReport(),
              style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('关闭', style: TextStyle(color: theme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, TeachingPlan plan, TeacherState state) {
    final theme = QThemeProvider.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text('删除授课计划',
            style: TextStyle(color: theme.textPrimary)),
        content: Text('确定删除「${plan.title}」吗？此操作不可撤销。',
            style: TextStyle(color: theme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消', style: TextStyle(color: theme.textHint)),
          ),
          TextButton(
            onPressed: () {
              state.deleteTeachingPlan(plan.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('删除', style: TextStyle(color: QColors.error)),
          ),
        ],
      ),
    );
  }
}
