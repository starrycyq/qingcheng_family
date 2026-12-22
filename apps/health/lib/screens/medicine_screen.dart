import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import '../models/health_models.dart';
import '../state/health_state.dart';

/// 吃药提醒页面 - 对齐设计稿（嫩芽绿配色）
class MedicineScreen extends StatelessWidget {
  const MedicineScreen({super.key});

  // 设计稿配色：嫩芽绿浅色（用于添加按钮渐变末端）
  static const Color _sproutLight = Color(0xFF66BB6A);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // 子页面头部
            _buildSubHeader(context, theme, topInset),
            // 内容区
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
                children: [
                  // 药品列表
                  if (state.medicineReminders.isEmpty)
                    _buildEmptyState(theme)
                  else
                    ...state.medicineReminders.map((medicine) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildMedicineCard(
                          context,
                          medicine,
                          state,
                          theme,
                        ),
                      );
                    }),

                  const SizedBox(height: 16),

                  // 添加药品按钮
                  _buildAddButton(context, state, theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 子页面头部 ====================

  Widget _buildSubHeader(
    BuildContext context,
    QThemeData theme,
    double topInset,
  ) {
    return Container(
      height: 56 + topInset,
      padding: EdgeInsets.only(top: topInset, left: 8, right: 8),
      child: Row(
        children: [
          // 返回按钮
          SizedBox(
            width: 40,
            height: 40,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).maybePop(),
                child: const Icon(Icons.arrow_back, size: 20),
              ),
            ),
          ),
          // 标题 + 副标题
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '吃药提醒',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '按时吃药，守护健康',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          // 右侧占位（与返回按钮对称）
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ==================== 空状态 ====================

  Widget _buildEmptyState(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(32),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.medication, size: 48, color: theme.textHint),
          const SizedBox(height: 12),
          Text(
            '还没有药品提醒',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: theme.textHint,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '点击下方按钮添加',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: theme.textHint,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 药品卡片 ====================

  Widget _buildMedicineCard(
    BuildContext context,
    MedicineReminder medicine,
    HealthState state,
    QThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 药名 + 开关
          Row(
            children: [
              // 44x44 药丸图标
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: medicine.enabled
                      ? theme.primaryColor.withValues(alpha: 0.1)
                      : theme.textHint.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.medication,
                  color: medicine.enabled
                      ? theme.primaryColor
                      : theme.textHint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              // 药名 + 服药时间
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      medicine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: medicine.enabled
                            ? theme.textPrimary
                            : theme.textHint,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      medicine.times.join('、'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: medicine.enabled
                            ? theme.textSecondary
                            : theme.textHint,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              // 开关
              Switch(
                value: medicine.enabled,
                onChanged: (v) => state.toggleMedicineEnabled(medicine.id, v),
                activeTrackColor: theme.primaryColor,
                activeThumbColor: Colors.white,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: QColors.warmBorder,
              ),
            ],
          ),

          if (medicine.enabled) ...[
            const SizedBox(height: 12),
            Container(
              height: 1,
              color: QColors.warmDivider,
            ),
            const SizedBox(height: 12),

            // 今日服药状态
            Text(
              '今日服药',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: theme.textHint,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: medicine.times.map((time) {
                final isTaken = medicine.todayTaken.contains(time);
                return _buildTimeChip(time, isTaken, theme, () {
                  state.markMedicineTaken(medicine.id, time);
                });
              }).toList(),
            ),

            // 删除按钮
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: _buildDeleteButton(
                () => _confirmDelete(context, state, medicine),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==================== 时间胶囊（今日服药） ====================

  Widget _buildTimeChip(
    String time,
    bool isTaken,
    QThemeData theme,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isTaken
                ? theme.primaryColor.withValues(alpha: 0.14)
                : QColors.warmMuted,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isTaken ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 13,
                color: isTaken ? theme.primaryColor : theme.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isTaken ? theme.primaryColor : theme.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 删除按钮 ====================

  Widget _buildDeleteButton(VoidCallback onPressed) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, size: 14, color: Colors.red),
              const SizedBox(width: 4),
              Text(
                '删除',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 添加药品按钮 ====================

  Widget _buildAddButton(
    BuildContext context,
    HealthState state,
    QThemeData theme,
  ) {
    return Container(
      width: double.infinity,
      height: 44,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, _sproutLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _showAddMedicineDialog(context, state),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  '添加药品',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 添加药品弹窗 ====================

  void _showAddMedicineDialog(BuildContext context, HealthState state) {
    final nameController = TextEditingController();
    final selectedTimes = <String>['08:00'];
    final selectedDays = List<int>.generate(7, (i) => i + 1); // 默认每天

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dialogTheme = QThemeProvider.of(ctx);
          return AlertDialog(
          title: const Text('添加药品'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '药品名称',
                    hintText: '如：维生素C',
                    prefixIcon: Icon(Icons.medication),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  '服药时间',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: dialogTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['08:00', '12:00', '14:00', '18:00', '22:00'].map((
                    time,
                  ) {
                    final isSelected = selectedTimes.contains(time);
                    return _buildDialogTimeChip(
                      time,
                      isSelected,
                      dialogTheme,
                      () {
                        setDialogState(() {
                          if (isSelected) {
                            selectedTimes.remove(time);
                          } else {
                            selectedTimes.add(time);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty || selectedTimes.isEmpty) return;

                final medicine = MedicineReminder(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  times: selectedTimes,
                  days: selectedDays,
                );

                // 保存到 state
                await state.addMedicine(medicine);

                // 设置提醒 - 使用系统默认声音和强震动
                for (final time in selectedTimes) {
                  final parts = time.split(':');
                  final hour = int.tryParse(parts[0]) ?? 8;
                  final minute = int.tryParse(parts[1]) ?? 0;

                  // 创建提醒配置
                  final config = ReminderConfig(
                    type: ReminderType.MEDICINE,
                    enabled: medicine.enabled,
                    hour: hour,
                    minute: minute,
                    repeatType: ReminderRepeatType.DAILY,
                    title: '吃药时间到了',
                    body: '请按时服用$name',
                    soundEnabled: true,
                    soundPath: 'default', // 使用系统默认声音
                    vibrationEnabled: true,
                    vibrationPattern: [0, 1000, 500, 1000], // 强震动
                    priority: ReminderPriority.HIGH,
                    channelId: 'medicine_channel',
                    channelName: '吃药提醒',
                    channelDescription: '按时服药提醒',
                  );

                  // 调用提醒服务
                  await ReminderService.instance.medicineReminder(
                    config: config,
                  );
                }

                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
              child: const Text('添加'),
            ),
          ],
        );
        },
      ),
    );
  }

  // 弹窗内时间胶囊（可选/已选）
  Widget _buildDialogTimeChip(
    String time,
    bool isSelected,
    QThemeData theme,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? theme.primaryColor : QColors.warmBorder,
            ),
          ),
          child: Center(
            child: Text(
              time,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : theme.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 确认删除弹窗 ====================

  void _confirmDelete(
    BuildContext context,
    HealthState state,
    MedicineReminder medicine,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除「${medicine.name}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              state.deleteMedicine(medicine.id);
              Navigator.pop(ctx);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
