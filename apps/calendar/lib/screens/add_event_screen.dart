import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../state/calendar_state.dart';
import '../utils/calendar_theme.dart';

/// 添加 / 编辑日程 - 全屏页面
///
/// 对齐设计稿 add-event.html：
/// 顶部应用栏(56) + 分组卡片表单 + 固定底部保存栏。
/// 当 [editEvent] 不为空时进入编辑模式，预填数据并调用 updateEvent；
/// 否则为新建模式，调用 addEvent。
class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key, this.preselectedDate, this.editEvent});

  /// 新建模式下预选的日期（用于默认开始时间）
  final DateTime? preselectedDate;

  /// 编辑模式下传入的已有日程
  final CalendarEvent? editEvent;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

/// 分类定义：将分类 chip 映射到事件模板与颜色。
/// 个人 没有专属模板，使用主题主色。
class _CategoryDef {
  const _CategoryDef(this.label, this.template);
  final String label;
  final EventTemplate? template;
}

const List<_CategoryDef> _kCategories = <_CategoryDef>[
  _CategoryDef('会议', EventTemplate.meeting),
  _CategoryDef('工作', EventTemplate.work),
  _CategoryDef('个人', null),
  _CategoryDef('学习', EventTemplate.study),
  _CategoryDef('聚餐', EventTemplate.dining),
  _CategoryDef('运动', EventTemplate.sport),
  _CategoryDef('生日', EventTemplate.birthday),
  _CategoryDef('其他', EventTemplate.other),
];

/// 提醒选项（分钟），仅作用于 UI，不写入 CalendarEvent（数据模型无该字段）
const List<({String label, int minutes})> _kReminders = <({String label, int minutes})>[
  (label: '15分钟', minutes: 15),
  (label: '30分钟', minutes: 30),
  (label: '1小时', minutes: 60),
];

/// 重复选项：不重复=normal，其余=recurring（简化处理）
const List<String> _kRepeatOptions = <String>[
  '不重复',
  '每天',
  '每周',
  '每月',
];

class _AddEventScreenState extends State<AddEventScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late bool _isAllDay;
  late DateTime _startTime;
  late DateTime _endTime;

  /// 提醒（分钟），null 表示未选
  int? _reminderMinutes;

  /// 重复选项索引，默认 0（不重复）
  int _repeatIndex = 0;

  /// 分类索引，null 表示未选（必填，保存时校验）
  int? _selectedCategoryIndex;

  bool _isSaving = false;

  bool get _isEditing => widget.editEvent != null;

  @override
  void initState() {
    super.initState();
    final event = widget.editEvent;
    if (event != null) {
      _titleController = TextEditingController(text: event.title);
      _locationController = TextEditingController(text: event.location ?? '');
      _notesController = TextEditingController(text: event.description ?? '');
      _isAllDay = event.isAllDay;
      _startTime = event.startTime;
      _endTime = event.endTime ?? event.startTime.add(const Duration(hours: 1));
      _selectedCategoryIndex = _categoryIndexFromTemplateKey(event.templateKey);
      _repeatIndex = event.category == EventCategory.recurring ? 1 : 0;
    } else {
      _titleController = TextEditingController();
      _locationController = TextEditingController();
      _notesController = TextEditingController();
      _isAllDay = false;
      final base = widget.preselectedDate ?? DateTime.now();
      _startTime = DateTime(base.year, base.month, base.day, 9, 0);
      _endTime = _startTime.add(const Duration(hours: 1));
      _repeatIndex = 0;
      _selectedCategoryIndex = null;
    }
    _reminderMinutes = null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// 根据 templateKey 反查分类索引（编辑模式预填）
  int? _categoryIndexFromTemplateKey(String? key) {
    if (key == null) return 2; // 个人 -> 无模板
    for (var i = 0; i < _kCategories.length; i++) {
      final t = _kCategories[i].template;
      if (t != null && t.name == key) return i;
    }
    return null;
  }

  String get _titleText => _isEditing ? '编辑日程' : '添加日程';

  // ---------------------------------------------------------------------------
  // 构建
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      // 不使用 Scaffold.appBar 以便精确控制 56px 高度与暖色分隔线
      body: Column(
        children: <Widget>[
          _buildAppBar(theme),
          Expanded(child: _buildBody(theme)),
          _buildSaveBar(theme),
        ],
      ),
    );
  }

  // —— 顶部应用栏 ——————————————————————————————————————————————

  Widget _buildAppBar(QThemeData theme) {
    return Container(
      decoration: const BoxDecoration(
        color: QColors.warmCard,
        border: Border(bottom: BorderSide(color: QColors.warmDivider, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: <Widget>[
              _buildIconButton(
                theme,
                icon: PhosphorIconsFill.arrowLeft,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    _titleText,
                    style: QTextStyles.titleMedium.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ),
              // 占位 spacer，保持标题居中
              const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(
    QThemeData theme, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QRadii.full),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: PhosphorIcon(icon, size: 22, color: theme.textPrimary),
        ),
      ),
    );
  }

  // —— 表单主体 ————————————————————————————————————————————————

  Widget _buildBody(QThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        _buildTitleCard(theme),
        _buildTimeCard(theme),
        _buildReminderCard(theme),
        _buildRepeatCard(theme),
        _buildCategoryCard(theme),
        _buildLocationCard(theme),
        _buildNotesCard(theme),
      ],
    );
  }

  /// 通用分组卡片：白底 + 暖边框 + 圆角16 + 16 内边距，底部 12 间距
  Widget _buildCard(QThemeData theme, {required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  /// 分组小标题：13/700，暖三级文字
  TextStyle _sectionTitleStyle(QThemeData theme) {
    return QTextStyles.labelLarge.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: theme.textHint,
      letterSpacing: 0.4,
    );
  }

  // —— 标题卡 ————————————————————————————————————————————————

  Widget _buildTitleCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        Text('日程标题', style: _sectionTitleStyle(theme)),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          textInputAction: TextInputAction.done,
          style: QTextStyles.bodyLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: _inputDecoration(theme, '请输入日程标题'),
        ),
      ],
    );
  }

  // —— 时间卡 ————————————————————————————————————————————————

  Widget _buildTimeCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        Text('时间', style: _sectionTitleStyle(theme)),
        const SizedBox(height: 12),
        // 全天开关行
        _buildAllDayRow(theme),
        const _WarmDivider(),
        // 开始时间行：日期区 + 时间区分别可点击
        _buildTimeRow(
          theme,
          dotColor: theme.primaryColor,
          label: '开始',
          dateText: _formatDate(_startTime),
          valueText: _isAllDay ? '全天' : _formatTime(_startTime),
          onDateTap: _pickStartDate,
          onTimeTap: _isAllDay ? null : _pickStartTime,
        ),
        if (!_isAllDay) ...<Widget>[
          const _WarmDivider(),
          _buildTimeRow(
            theme,
            dotColor: QColors.warmMutedForeground,
            label: '结束',
            dateText: _formatDate(_endTime),
            valueText: _formatTime(_endTime),
            onDateTap: _pickEndDate,
            onTimeTap: _pickEndTime,
          ),
        ],
      ],
    );
  }

  Widget _buildAllDayRow(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '全天',
                  style: QTextStyles.bodyLarge.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '开启后仅关联日期，不限定时段',
                  style: QTextStyles.bodySmall.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isAllDay,
            activeThumbColor: theme.primaryColor,
            onChanged: (bool v) => setState(() => _isAllDay = v),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRow(
    QThemeData theme, {
    required Color dotColor,
    required String label,
    required String dateText,
    required String valueText,
    required VoidCallback onDateTap,
    VoidCallback? onTimeTap,
  }) {
    final dateInkWell = InkWell(
      onTap: onDateTap,
      borderRadius: BorderRadius.circular(QRadii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 36,
              child: Text(
                label,
                style: QTextStyles.labelLarge.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              dateText,
              style: QTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );

    final timeInkWell = InkWell(
      onTap: onTimeTap,
      borderRadius: BorderRadius.circular(QRadii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              valueText,
              style: QTextStyles.numericSmall.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: onTimeTap == null ? theme.textHint : theme.textPrimary,
                letterSpacing: -0.02,
              ),
            ),
            const SizedBox(width: 4),
            PhosphorIcon(
              PhosphorIconsFill.caretRight,
              size: 16,
              color: theme.textHint,
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          dateInkWell,
          const Spacer(),
          timeInkWell,
        ],
      ),
    );
  }

  // —— 提醒卡 ————————————————————————————————————————————————

  Widget _buildReminderCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        _buildHorizontalChips(
          theme,
          title: '提醒',
          chips: <Widget>[
            for (final r in _kReminders)
              _buildChip(
                theme,
                label: r.label,
                selected: _reminderMinutes == r.minutes,
                onTap: () => setState(() {
                  _reminderMinutes =
                      _reminderMinutes == r.minutes ? null : r.minutes;
                }),
              ),
          ],
        ),
      ],
    );
  }

  // —— 重复卡 ————————————————————————————————————————————————

  Widget _buildRepeatCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        _buildHorizontalChips(
          theme,
          title: '重复',
          chips: <Widget>[
            for (var i = 0; i < _kRepeatOptions.length; i++)
              _buildChip(
                theme,
                label: _kRepeatOptions[i],
                selected: _repeatIndex == i,
                onTap: () => setState(() => _repeatIndex = i),
              ),
          ],
        ),
      ],
    );
  }

  // —— 分类卡 ————————————————————————————————————————————————

  Widget _buildCategoryCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        _buildHorizontalChips(
          theme,
          title: '分类',
          chips: <Widget>[
            for (var i = 0; i < _kCategories.length; i++)
              _buildChip(
                theme,
                label: _kCategories[i].label,
                selected: _selectedCategoryIndex == i,
                onTap: () => setState(() => _selectedCategoryIndex = i),
              ),
          ],
        ),
      ],
    );
  }

  // —— 地点卡 ————————————————————————————————————————————————

  Widget _buildLocationCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        Text('地点', style: _sectionTitleStyle(theme)),
        const SizedBox(height: 8),
        TextField(
          controller: _locationController,
          textInputAction: TextInputAction.done,
          style: QTextStyles.bodyLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: _inputDecoration(theme, '添加地点').copyWith(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: PhosphorIcon(
                PhosphorIconsFill.mapPin,
                size: 18,
                color: theme.textHint,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
          ),
        ),
      ],
    );
  }

  // —— 备注卡 ————————————————————————————————————————————————

  Widget _buildNotesCard(QThemeData theme) {
    return _buildCard(
      theme,
      children: <Widget>[
        Text('备注', style: _sectionTitleStyle(theme)),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 4,
          minLines: 3,
          keyboardType: TextInputType.multiline,
          style: QTextStyles.bodyLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
          decoration: _inputDecoration(theme, '添加备注'),
        ),
      ],
    );
  }

  // —— 通用 chip（紧凑横向排列用） ————————————————————————————————————————————————

  Widget _buildChip(
    QThemeData theme, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.full),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? theme.primaryColor.withValues(alpha: 0.12)
                : QColors.warmMuted,
            border: selected
                ? Border.all(color: theme.primaryColor.withValues(alpha: 0.4), width: 1)
                : Border.all(color: QColors.warmBorder, width: 1),
            borderRadius: QRadii.fullRadius,
          ),
          child: Text(
            label,
            style: QTextStyles.labelLarge.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected
                  ? theme.primaryColor
                  : QColors.warmMutedForeground,
            ),
          ),
        ),
      ),
    );
  }

  /// 单行横向 chip 列表容器：左侧标题 + 右侧可滚动 chip 行
  Widget _buildHorizontalChips(QThemeData theme, {
    required String title,
    required List<Widget> chips,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: _sectionTitleStyle(theme)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: chips
                .expand((w) => <Widget>[w, const SizedBox(width: 8)])
                .toList()
              ..removeLast(),
          ),
        ),
      ],
    );
  }

  // —— 输入框装饰 ————————————————————————————————————————————————

  InputDecoration _inputDecoration(QThemeData theme, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: QTextStyles.bodyMedium.copyWith(
        color: theme.textHint,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: QColors.warmCard,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: QRadii.mdRadius,
        borderSide: const BorderSide(color: QColors.warmBorder, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: QRadii.mdRadius,
        borderSide: const BorderSide(color: QColors.warmBorder, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: QRadii.mdRadius,
        borderSide: BorderSide(color: theme.primaryColor, width: 2),
      ),
    );
  }

  // —— 底部保存栏 ————————————————————————————————————————————————

  Widget _buildSaveBar(QThemeData theme) {
    return Container(
      decoration: const BoxDecoration(
        color: QColors.warmCard,
        border: Border(top: BorderSide(color: QColors.warmDivider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 1,
                child: _buildButton(
                  theme,
                  label: '取消',
                  background: QColors.warmMuted,
                  foreground: theme.textPrimary,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _buildButton(
                  theme,
                  label: '保存',
                  background: theme.primaryColor,
                  foreground: QColors.pureWhite,
                  onTap: _save,
                  loading: _isSaving,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
    QThemeData theme, {
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return Material(
      color: background,
      borderRadius: QRadii.mdRadius,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: QRadii.mdRadius,
        child: SizedBox(
          height: 44,
          child: Center(
            child: loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(foreground),
                    ),
                  )
                : Text(
                    label,
                    style: QTextStyles.buttonMedium.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 日期 / 时间选择
  // ---------------------------------------------------------------------------

  /// 下拉列表式时间选择器（替代圆形转盘 showTimePicker）
  ///
  /// 以底部弹出面板呈现：左侧小时下拉(0-23)，右侧分钟下拉(0-59，步进5)，
  /// 中间冒号分隔，下方确认/取消按钮。
  Future<TimeOfDay?> _pickTimeWithDropdown(TimeOfDay initial) {
    int hour = initial.hour;
    // 分钟对齐到 5 步进，保证初始值存在于下拉项中
    int minute = (initial.minute / 5).round() * 5;
    if (minute >= 60) minute = 55;
    final theme = QThemeProvider.of(context);

    return showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // 拖拽指示条
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: theme.textHint.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      '选择时间',
                      style: QTextStyles.titleSmall.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // 双下拉行
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _buildDropdownField(
                            theme,
                            label: '时',
                            value: hour,
                            items: List.generate(24, (i) => i),
                            onChanged: (v) =>
                                setSheetState(() => hour = v ?? hour),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            ':',
                            style: QTextStyles.titleLarge.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: theme.textPrimary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _buildDropdownField(
                            theme,
                            label: '分',
                            value: minute,
                            items: List.generate(12, (i) => i * 5),
                            onChanged: (v) =>
                                setSheetState(() => minute = v ?? minute),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // 确认 / 取消
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _buildButton(
                            theme,
                            label: '取消',
                            background: QColors.warmMuted,
                            foreground: theme.textPrimary,
                            onTap: () => Navigator.of(ctx).pop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _buildButton(
                            theme,
                            label: '确认',
                            background: theme.primaryColor,
                            foreground: QColors.pureWhite,
                            onTap: () =>
                                Navigator.of(ctx).pop(TimeOfDay(hour: hour, minute: minute)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// 单个下拉字段：标签置顶 + DropdownButtonFormField
  Widget _buildDropdownField(
    QThemeData theme, {
    required String label,
    required int value,
    required List<int> items,
    required ValueChanged<int?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: _sectionTitleStyle(theme),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: QColors.warmCard,
            borderRadius: QRadii.mdRadius,
            border: Border.all(color: QColors.warmBorder, width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              icon: PhosphorIcon(
                PhosphorIconsFill.caretDown,
                size: 18,
                color: theme.textHint,
              ),
              style: QTextStyles.titleLarge.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              items: items
                  .map((v) => DropdownMenuItem<int>(
                        value: v,
                        child: Text(v.toString().padLeft(2, '0')),
                      ))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  /// 仅选日期（开始）：保留原时分，替换年月日
  Future<void> _pickStartDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _startTime,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2100, 12, 31),
      locale: const Locale('zh', 'CN'),
    );
    if (pickedDate == null || !mounted) return;
    setState(() {
      _startTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _startTime.hour,
        _startTime.minute,
      );
      if (!_endTime.isAfter(_startTime)) {
        _endTime = _startTime.add(const Duration(hours: 1));
      }
    });
  }

  /// 仅选时间（开始）：保留原年月日，替换时分
  Future<void> _pickStartTime() async {
    final pickedTime = await _pickTimeWithDropdown(
      TimeOfDay.fromDateTime(_startTime),
    );
    if (pickedTime == null || !mounted) return;
    setState(() {
      _startTime = DateTime(
        _startTime.year,
        _startTime.month,
        _startTime.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      if (!_endTime.isAfter(_startTime)) {
        _endTime = _startTime.add(const Duration(hours: 1));
      }
    });
  }

  /// 仅选日期（结束）：不早于开始日期，保留原时分
  Future<void> _pickEndDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _endTime,
      firstDate: _startTime,
      lastDate: DateTime(2100, 12, 31),
      locale: const Locale('zh', 'CN'),
    );
    if (pickedDate == null || !mounted) return;
    DateTime next = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      _endTime.hour,
      _endTime.minute,
    );
    if (!next.isAfter(_startTime)) {
      next = _startTime.add(const Duration(hours: 1));
    }
    setState(() => _endTime = next);
  }

  /// 仅选时间（结束）：保留原年月日，替换时分；不早于开始时间
  Future<void> _pickEndTime() async {
    final pickedTime = await _pickTimeWithDropdown(
      TimeOfDay.fromDateTime(_endTime),
    );
    if (pickedTime == null || !mounted) return;
    DateTime next = DateTime(
      _endTime.year,
      _endTime.month,
      _endTime.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    if (!next.isAfter(_startTime)) {
      next = _startTime.add(const Duration(hours: 1));
    }
    setState(() => _endTime = next);
  }

  // ---------------------------------------------------------------------------
  // 保存
  // ---------------------------------------------------------------------------

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showSnack('请输入日程标题');
      return;
    }
    if (_selectedCategoryIndex == null) {
      _showSnack('请选择分类');
      return;
    }

    final theme = QThemeProvider.of(context);
    final category = _kCategories[_selectedCategoryIndex!];
    final color = category.template?.color ?? theme.primaryColor;
    final templateKey = category.template?.name;
    final eventCategory = _repeatIndex == 0
        ? EventCategory.normal
        : EventCategory.recurring;

    final notes = _notesController.text.trim();
    final location = _locationController.text.trim();

    final event = CalendarEvent(
      id: _isEditing
          ? widget.editEvent!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: notes.isEmpty ? null : notes,
      startTime: _startTime,
      endTime: _isAllDay ? null : _endTime,
      location: location.isEmpty ? null : location,
      color: color,
      isAllDay: _isAllDay,
      templateKey: templateKey,
      category: eventCategory,
    );

    setState(() => _isSaving = true);
    try {
      final state = context.read<CalendarState>();
      if (_isEditing) {
        await state.updateEvent(event);
      } else {
        await state.addEvent(event);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        _showSnack('保存失败，请重试');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 格式化
  // ---------------------------------------------------------------------------

  String _formatDate(DateTime d) => '${d.month}月${d.day}日';

  String _formatTime(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

/// 暖色分隔线（1px）
class _WarmDivider extends StatelessWidget {
  const _WarmDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      color: QColors.warmDivider,
    );
  }
}
