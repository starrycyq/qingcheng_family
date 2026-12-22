import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:url_launcher/url_launcher.dart';
import '../state/search_state.dart';

/// 搜索页面
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _doSearch(SearchState state, {String? query}) {
    final text = (query ?? _controller.text).trim();
    if (text.isEmpty) return;
    _controller.text = text;
    _focusNode.unfocus();
    state.search(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<SearchState>();

    final hasResults = state.results.isNotEmpty || state.summary.isNotEmpty || state.isSearching;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(theme),
            _buildSearchBar(theme, state),
            Expanded(
              child: hasResults
                  ? _buildResultsView(state, theme)
                  : _buildHomeView(state, theme),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 顶部标题栏 ====================

  Widget _buildHeader(QThemeData theme) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      child: Text(
        '清诚快搜',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: theme.textPrimary,
        ),
      ),
    );
  }

  // ==================== 搜索栏 ====================

  Widget _buildSearchBar(QThemeData theme, SearchState state) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      height: 48,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _focusNode.hasFocus
              ? theme.primaryColor.withAlpha(76)
              : theme.textHint.withAlpha(25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withAlpha(4),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(
            Icons.search,
            size: 20,
            color: _focusNode.hasFocus ? theme.primaryColor : theme.textHint,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              style: TextStyle(fontSize: 15, color: theme.textPrimary),
              decoration: InputDecoration(
                hintText: '搜索网页、应用、知识...',
                hintStyle: TextStyle(fontSize: 15, color: theme.textHint),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => _doSearch(state),
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.close_rounded, color: theme.textHint, size: 17),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: () {
                _controller.clear();
                state.clearResults();
                setState(() {});
              },
            )
          else
            const SizedBox(width: 8),
          Container(width: 1, height: 20, color: theme.textHint.withAlpha(25)),
          GestureDetector(
            onTap: () => _doSearch(state),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                '搜索',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: theme.primaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 主页视图（空态）====================

  Widget _buildHomeView(SearchState state, QThemeData theme) {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (state.history.isNotEmpty) _buildHistoryPreview(state, theme),
        _buildDiscover(state, theme),
      ],
    );
  }

  /// 搜索历史预览（最近 5 条）
  Widget _buildHistoryPreview(SearchState state, QThemeData theme) {
    // 首页只展示今天的搜索历史，避免持续堆积
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recent = state.history
        .where((h) => h.dateTime.isAfter(today.subtract(const Duration(seconds: 1))))
        .take(5)
        .toList();

    // 今天没有历史就不显示整个区块
    if (recent.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('搜索历史', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: theme.textPrimary)),
              GestureDetector(
                onTap: () { state.clearHistory(); _toast('已清空历史'); },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text('清空', style: TextStyle(fontSize: 12.5, color: theme.textSecondary)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.textHint.withAlpha(20)),
              boxShadow: [
                BoxShadow(color: theme.textPrimary.withAlpha(4), blurRadius: 2, offset: const Offset(0, 1)),
              ],
            ),
            child: Column(
              children: List.generate(recent.length, (i) {
                final item = recent[i];
                final isLast = i == recent.length - 1;
                return _historyRow(item, theme, isLast, () => _doSearch(state, query: item.query));
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyRow(HistoryItem item, QThemeData theme, bool isLast, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: isLast
            ? null
            : BoxDecoration(border: Border(bottom: BorderSide(color: theme.textHint.withAlpha(15)))),
        child: Row(
          children: [
            Icon(Icons.access_time_rounded, size: 16, color: theme.textHint),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.query,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatHistoryTime(item.dateTime),
                    style: TextStyle(fontSize: 11.5, color: theme.textHint),
                  ),
                ],
              ),
            ),
            Icon(Icons.refresh_rounded, size: 18, color: theme.textHint),
          ],
        ),
      ),
    );
  }

  /// 发现区
  Widget _buildDiscover(SearchState state, QThemeData theme) {
    final items = state.allDiscoverItems;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('发现', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: theme.textPrimary)),
              GestureDetector(
                onTap: () => _showAddDiscoverSheet(state, theme),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16, color: theme.primaryColor),
                      const SizedBox(width: 2),
                      Text('添加', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: theme.primaryColor)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.asMap().entries.map((entry) {
            final item = entry.value;
            final customIndex = item.isCustom
                ? state.customDiscoverItems.indexOf(item)
                : -1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _discoverCard(item, theme, () => _doSearch(state, query: item.query),
                  item.isCustom ? () => _confirmRemoveDiscover(state, customIndex, theme) : null),
            );
          }),
        ],
      ),
    );
  }

  Widget _discoverCard(DiscoverItem item, QThemeData theme, VoidCallback onTap, VoidCallback? onLongPress) {
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.textHint.withAlpha(20)),
            boxShadow: [
              BoxShadow(color: theme.textPrimary.withAlpha(4), blurRadius: 2, offset: const Offset(0, 1)),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item.icon, size: 20, color: theme.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(item.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textPrimary)),
                        if (item.isCustom) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withAlpha(15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('自定义', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: theme.primaryColor)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(item.desc, style: TextStyle(fontSize: 12.5, color: theme.textSecondary, height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmRemoveDiscover(SearchState state, int index, QThemeData theme) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('删除发现项', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.textPrimary)),
        content: Text('确定要删除这个自定义发现项吗？', style: TextStyle(fontSize: 14, color: theme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('取消', style: TextStyle(color: theme.textSecondary))),
          TextButton(
            onPressed: () {
              state.removeDiscoverItem(index);
              Navigator.pop(ctx);
            },
            child: Text('删除', style: TextStyle(color: theme.errorColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  /// 添加自定义发现项 - 底部弹窗
  void _showAddDiscoverSheet(SearchState state, QThemeData theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _AddDiscoverSheet(state: state, theme: theme),
    );
  }

  // ==================== 结果视图 ====================

  Widget _buildResultsView(SearchState state, QThemeData theme) {
    // 搜索中且无结果 → 加载
    if (state.isSearching && state.results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 36, height: 36, child: CircularProgressIndicator(strokeWidth: 2.5, color: theme.primaryColor)),
            const SizedBox(height: 14),
            Text('正在搜索...', style: TextStyle(fontSize: 14, color: theme.textSecondary)),
          ],
        ),
      );
    }

    // 有错误且无结果
    if (state.results.isEmpty && state.summary.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.travel_explore_rounded, size: 40, color: theme.textHint.withAlpha(100)),
              const SizedBox(height: 12),
              Text(state.error ?? '未找到相关结果', style: TextStyle(fontSize: 14, color: theme.textSecondary)),
            ],
          ),
        ),
      );
    }

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
      children: [
        if (state.summary.isNotEmpty) _buildSummaryCard(state, theme),
        if (state.results.isNotEmpty && state.isSummarizing && state.summary.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.5, color: theme.primaryColor)),
                const SizedBox(width: 8),
                Text(state.brainAvailable ? '正在AI总结...' : '正在智能提炼...', style: TextStyle(fontSize: 12, color: theme.textSecondary)),
              ],
            ),
          ),
        if (state.results.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Row(
              children: [
                Text('搜索结果', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textPrimary)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${state.results.length}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.primaryColor)),
                ),
                if (state.isSearching) ...[
                  const SizedBox(width: 8),
                  SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.5, color: theme.primaryColor)),
                  const SizedBox(width: 4),
                  Text('加载中...', style: TextStyle(fontSize: 11, color: theme.textHint)),
                ],
              ],
            ),
          ),
          ...state.results.asMap().entries.map((e) => _ResultCard(result: e.value, index: e.key, theme: theme)),
          if (state.isSearching)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: theme.primaryColor)),
                  const SizedBox(width: 8),
                  Text('正在获取更多结果...', style: TextStyle(fontSize: 12, color: theme.textHint)),
                ],
              ),
            ),
        ],
      ],
    );
  }

  /// AI 摘要卡片
  Widget _buildSummaryCard(SearchState state, QThemeData theme) {
    final isAI = state.summarySource == 'ai';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isAI
              ? [theme.primaryColor, theme.primaryColor.withAlpha(220)]
              : [const Color(0xFF2D9CDB), const Color(0xFF2D9CDB).withAlpha(220)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isAI ? Icons.auto_awesome_rounded : Icons.psychology_rounded, color: Colors.white, size: 17),
              const SizedBox(width: 6),
              Text(isAI ? 'AI智能总结' : '智能提炼', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: Colors.white.withAlpha(30), borderRadius: BorderRadius.circular(4)),
                child: Text(isAI ? '大脑AI' : '本地算法', style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(200))),
              ),
              if (state.isSummarizing) ...[
                const SizedBox(width: 8),
                SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white70)),
              ],
            ],
          ),
          const SizedBox(height: 9),
          SelectableText(state.summary, style: TextStyle(fontSize: 12.5, color: Colors.white.withAlpha(235), height: 1.55)),
        ],
      ),
    );
  }

  // ==================== 工具 ====================

  String _formatHistoryTime(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tDay = DateTime(t.year, t.month, t.day);
    final hm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (tDay == today) return hm;
    if (tDay == yesterday) return '昨天 $hm';
    if (now.difference(t).inDays < 7) {
      const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      return '${weekdays[t.weekday - 1]} $hm';
    }
    return '${t.month}月${t.day}日';
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  QThemeData get theme => QThemeProvider.of(context);
}

// ==================== 添加发现项弹窗 ====================

/// 可选图标列表
const _iconChoices = <_IconChoice>[
  _IconChoice(code: 0xe318, label: '搜索'),     // search
  _IconChoice(code: 0xe06d, label: '天气'),     // wb_sunny
  _IconChoice(code: 0xe1b2, label: '新闻'),     // article
  _IconChoice(code: 0xe8b7, label: '股票'),     // show_chart
  _IconChoice(code: 0xe8b6, label: '翻译'),     // translate
  _IconChoice(code: 0xe1bc, label: '计算'),     // calculate
  _IconChoice(code: 0xe15a, label: '快递'),     // local_shipping
  _IconChoice(code: 0xe87c, label: '视频'),     // video
  _IconChoice(code: 0xe873, label: '音乐'),     // music_note
  _IconChoice(code: 0xe88f, label: '游戏'),     // sports_esports
  _IconChoice(code: 0xe56c, label: '购物'),     // shopping_bag
  _IconChoice(code: 0xe0c9, label: '美食'),     // restaurant
  _IconChoice(code: 0xe87d, label: '健康'),     // health_and_safety
  _IconChoice(code: 0xe80c, label: '旅行'),     // flight
  _IconChoice(code: 0xe037, label: '书籍'),     // book
  _IconChoice(code: 0xe06f, label: '科技'),     // memory
];

class _IconChoice {
  const _IconChoice({required this.code, required this.label});
  final int code;
  final String label;
  IconData get icon => IconData(code, fontFamily: 'MaterialIcons');
}

class _AddDiscoverSheet extends StatefulWidget {
  const _AddDiscoverSheet({required this.state, required this.theme});
  final SearchState state;
  final QThemeData theme;

  @override
  State<_AddDiscoverSheet> createState() => _AddDiscoverSheetState();
}

class _AddDiscoverSheetState extends State<_AddDiscoverSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _queryCtrl = TextEditingController();
  int _selectedIcon = 0xe318;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(
                      color: theme.textHint.withAlpha(40),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('添加发现项', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: theme.textPrimary)),
                const SizedBox(height: 16),
                _label('标题', theme),
                _input(_titleCtrl, '如：每日英语听力', theme),
                const SizedBox(height: 12),
                _label('描述', theme),
                _input(_descCtrl, '如：BBC 6分钟英语，碎片时间练听力', theme, maxLines: 2),
                const SizedBox(height: 12),
                _label('搜索关键词', theme),
                _input(_queryCtrl, '如：英语听力', theme),
                const SizedBox(height: 16),
                _label('选择图标', theme),
                const SizedBox(height: 8),
                _iconGrid(theme),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _onAdd,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('添加', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textSecondary)),
    );
  }

  Widget _input(TextEditingController ctrl, String hint, QThemeData theme, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: theme.textHint.withAlpha(12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        style: TextStyle(fontSize: 14, color: theme.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 14, color: theme.textHint),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _iconGrid(QThemeData theme) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _iconChoices.map((choice) {
        final selected = choice.code == _selectedIcon;
        return GestureDetector(
          onTap: () => setState(() => _selectedIcon = choice.code),
          child: Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: selected ? theme.primaryColor.withAlpha(15) : theme.textHint.withAlpha(8),
              borderRadius: BorderRadius.circular(10),
              border: selected ? Border.all(color: theme.primaryColor, width: 1.5) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(choice.icon, size: 20, color: selected ? theme.primaryColor : theme.textSecondary),
                const SizedBox(height: 2),
                Text(choice.label, style: TextStyle(fontSize: 9, color: selected ? theme.primaryColor : theme.textHint)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _onAdd() {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final query = _queryCtrl.text.trim();

    if (title.isEmpty || query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('标题和搜索关键词不能为空'),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          backgroundColor: widget.theme.errorColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    widget.state.addDiscoverItem(DiscoverItem(
      title: title,
      desc: desc.isEmpty ? query : desc,
      query: query,
      iconCode: _selectedIcon,
      isCustom: true,
    ));

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('已添加到发现'),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        backgroundColor: widget.theme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

// ==================== 结果卡片 ====================

class _ResultCard extends StatefulWidget {
  const _ResultCard({required this.result, required this.index, required this.theme});
  final SearchResult result;
  final int index;
  final QThemeData theme;

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final t = widget.theme;

    return FadeTransition(
      opacity: _anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(_anim),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: t.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.textHint.withAlpha(15)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => _openUrl(r.url),
              onLongPress: () => _copyUrl(r.url, t),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 21, height: 21,
                          decoration: BoxDecoration(color: t.primaryColor, borderRadius: BorderRadius.circular(5)),
                          child: Center(child: Text('${widget.index + 1}', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700))),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(r.title, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: t.primaryColor), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.open_in_new_rounded, size: 14, color: t.textHint.withAlpha(120)),
                      ],
                    ),
                    if (r.snippet.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(r.snippet, style: TextStyle(fontSize: 12, color: t.textSecondary, height: 1.5), maxLines: 3, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.link_rounded, size: 12, color: t.textHint.withAlpha(120)),
                        const SizedBox(width: 3),
                        Flexible(child: Text(_formatUrl(r.url), style: TextStyle(fontSize: 11, color: t.textHint), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        _SourceBadge(source: r.source, theme: t),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatUrl(String url) {
    try {
      return Uri.parse(url).host.replaceAll('www.', '');
    } catch (_) {
      return url;
    }
  }

  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  void _copyUrl(String url, QThemeData theme) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('链接已复制'),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source, required this.theme});
  final String source;
  final QThemeData theme;

  @override
  Widget build(BuildContext context) {
    final isBing = source == 'bing';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: (isBing ? const Color(0xFF2932E1) : const Color(0xFFDE5833)).withAlpha(18),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isBing ? 'Bing' : 'DDG',
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: isBing ? const Color(0xFF2932E1) : const Color(0xFFDE5833)),
      ),
    );
  }
}
