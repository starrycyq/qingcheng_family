import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 文言翻译页面
class ClassicalScreen extends StatefulWidget {
  const ClassicalScreen({super.key});

  @override
  State<ClassicalScreen> createState() => _ClassicalScreenState();
}

class _ClassicalScreenState extends State<ClassicalScreen> {
  static const _accentColor = Color(0xFF795548);

  static final _classicalDict = <String, String>{
    // 代词
    '吾': '我', '余': '我', '予': '我', '朕': '我',
    '汝': '你', '尔': '你', '若': '你', '乃': '你',
    '彼': '他/那', '其': '他/它/那', '之': '他/它/的',
    '此': '这', '斯': '这', '是': '这',
    '孰': '谁', '何': '什么/怎么', '奚': '什么',
    '莫': '没有人/没有', '或': '有人/有时',
    '诸': '各/之于', '焉': '于此/于之',
    // 虚词/助词
    '也': '是/啊', '矣': '了', '乎': '吗/呢',
    '哉': '啊/呢', '耶': '吗/呢', '欤': '吗/呢',
    '盖': '大概/因为', '夫': '那/发语词',
    '惟': '只/只有', '唯': '只/只有', '但': '只/只是',
    '徒': '只/白白地', '独': '唯独/难道',
    '竟': '竟然/最终', '曾': '曾经/竟然',
    '尝': '曾经', '既': '已经/既然', '已': '已经',
    '将': '将要/率领', '且': '将要/而且',
    '方': '正在/刚', '适': '刚/恰好',
    '素': '一向/白白地', '雅': '一向/很',
    '即': '就/立即', '辄': '就/总是',
    '每': '常常', '数': '屡次/多次', '屡': '多次',
    '复': '又/再', '更': '再/更加',
    '尚': '还/尚且', '犹': '还/如同',
    // 连词
    '虽': '虽然', '然': '但是/这样', '而': '但是/而且',
    '则': '那么/就', '乃': '于是/竟然',
    '因': '于是/凭借', '遂': '于是', '故': '所以',
    '以': '用/因为/用来', '为': '被/为了/做/成为',
    '与': '和/同/跟', '及': '和/到', '暨': '和/及',
    '若': '如果/像', '如': '如果/像', '苟': '如果',
    '使': '假使/让', '令': '假使/让',
    '纵': '即使', '第': '即使/但', '藉': '即使',
    '宁': '难道/宁可', '岂': '难道/怎么',
    '安': '怎么/哪里', '焉': '怎么/哪里',
    '胡': '为什么', '曷': '什么时候/为什么',
    // 介词
    '于': '在/向/对于', '於': '在/向/对于',
    '自': '从/自从', '由': '从/经由',
    '从': '跟随/自从', '至': '到',
    '及': '到/等到', '比': '等到/并列',
    '当': '在/面对', '临': '面对/将要',
    '向': '对着/从前', '对': '对着',
    '替': '代替',
    '同': '跟/和',
    '乎': '在/比',
    // 常用动词
    '曰': '说', '云': '说', '谓': '说/对…说',
    '言': '说/话', '语': '说/告诉',
    '道': '说/路/道理', '陈': '陈述',
    '白': '告诉/禀告', '禀': '禀告',
    '谏': '规劝', '讽': '委婉劝说',
    '观': '看', '见': '看见/被', '视': '看',
    '望': '远看/希望', '顾': '回头看/拜访',
    '察': '观察', '窥': '偷看/观察',
    '闻': '听到/闻名', '听': '听从',
    '食': '吃', '啖': '吃', '饮': '喝',
    '行': '走/做', '走': '跑/逃跑',
    '趋': '小步快走', '步': '走/步行',
    '奔': '跑', '驰': '奔跑/疾驰',
    '至': '到达', '往': '去/前往', '去': '离开/距离',
    '归': '回去/归附', '还': '返回',
    '入': '进入', '出': '出去/发出',
    '登': '登上', '升': '上升/登上',
    '降': '下降/投降', '下': '下去/下达',
    '上': '上去/呈上', '进': '前进/进献',
    '退': '后退', '却': '退却/推辞',
    '居': '居住/处于', '处': '居住/处于',
    '坐': '坐着/因为', '立': '站立/建立',
    '卧': '躺', '寝': '睡觉',
    '起': '起来/兴起', '兴': '兴起/发动',
    '作': '起来/创作',
    '举': '举起/发动', '执': '拿/掌握',
    '持': '拿/保持', '秉': '拿着/主持',
    '操': '拿着/从事', '握': '握着',
    '奉': '捧着/进献', '献': '进献',
    '受': '接受/遭受', '纳': '接受/收纳',
    '授': '授予', '赐': '赏赐', '予': '给',
    '遗': '赠送/遗留', '馈': '赠送',
    '假': '借/借助', '借': '借',
    '贷': '借出/借入', '乞': '乞求',
    '求': '寻求/要求', '索': '索要/寻找',
    '购': '购买/悬赏', '市': '买/市场',
    '贾': '买/商人', '鬻': '卖',
    '售': '卖', '沽': '买/卖',
    '知': '知道/了解', '识': '认识/知道',
    '晓': '知道/天亮', '悟': '领悟',
    '觉': '觉得/醒来', '省': '反省/探望',
    '思': '思考/思念', '念': '想/惦念',
    '忆': '回忆', '怀': '想念/胸怀',
    '虑': '考虑/担忧', '谋': '谋划',
    '计': '计算/计策', '策': '策划/马鞭',
    '图': '谋划/地图', '画': '谋划/绘画',
    '度': '揣度/衡量', '量': '衡量/估量',
    '料': '预料/估计', '测': '测量/推测',
    '卜': '占卜/预测',
    // 形容词/副词
    '美': '美丽/美好', '善': '好/善于',
    '佳': '好', '良': '好/善良',
    '恶': '不好/凶恶', '劣': '不好',
    '巨': '大', '宏': '大', '硕': '大',
    '微': '小/暗中/不', '细': '小/细',
    '深': '深', '浅': '浅',
    '高': '高', '低': '低/矮',
    '远': '远', '近': '近',
    '速': '快', '疾': '快/急速',
    '徐': '慢', '缓': '慢',
    '厚': '厚', '薄': '薄',
    '重': '重/重要', '轻': '轻',
    '甘': '甜', '苦': '苦',
    '寒': '冷', '暑': '热', '炎': '炎热',
    '贫': '穷', '穷': '困窘/尽头',
    '富': '富有', '饶': '富饶',
    // 古今异义
    '妻子': '妻子和儿女', '地方': '土地方圆',
    '其实': '它的果实/实际上', '可以': '可以用来',
    '虽然': '虽然这样', '于是': '在这时/因此',
    '然后': '这样以后', '所以': '用来…的原因/所以',
    '无论': '不要说', '卑鄙': '地位低见识浅',
    '交通': '交错相通', '绝境': '与世隔绝的地方',
    '中间': '中间夹杂', '结束': '整理好行装',
    '牺牲': '祭祀用的牲畜', '烈士': '有节操的男子',
    '感激': '感动激奋', '痛恨': '痛心遗憾',
    '开张': '扩大', '猖獗': '失败/倾覆',
    '扶将': '扶持',
    '可怜': '可爱/可惜', '无赖': '活泼/无聊',
    '颜色': '脸色/容貌', '形容': '形体容貌',
    '风流': '有才学/风韵', '青春': '春天',
    '豪华': '青春年华', '风骚': '文学才华',
    '爪牙': '得力助手', '走狗': '猎犬',
    '无日': '不久', '会': '恰逢/适逢',
    '间': '秘密地/偶尔',
    '寻': '不久', '既而': '不久',
    '旋': '随即/不久', '俄而': '不久',
    '少顷': '一会儿', '顷刻': '一会儿',
    '倏忽': '忽然', '须臾': '一会儿',
    '良久': '很久', '久之': '很久',
  };

  final _inputController = TextEditingController();
  String _output = '';
  String _mode = '文言 → 白话';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final input = _inputController.text;
    setState(() {
      _output = switch (_mode) {
        '文言 → 白话' => _classicalToVernacular(input),
        '白话 → 文言' => _vernacularToClassical(input),
        _ => input,
      };
    });
  }

  String _classicalToVernacular(String text) {
    var result = text;
    for (final entry in _classicalDict.entries) {
      result = result.replaceAll(entry.key, '[${entry.value}]');
    }
    return result;
  }

  String _vernacularToClassical(String text) {
    var result = text;
    for (final entry in _classicalDict.entries) {
      for (final v in entry.value.split('/')) {
        result = result.replaceAll(v, entry.key);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.menu_book,
              title: '文言翻译',
              subtitle: '文言 ↔ 白话',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFF8D6E63)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 词典数量
          SliverToBoxAdapter(
            child: Padding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              child: Text(
                '内置词典：${_classicalDict.length} 个常用字',
                style: QTextStyles.bodySmall.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ),
          ),

          // 模式切换
          SliverToBoxAdapter(child: _buildModeSelector(theme)),

          // 输入区域
          SliverToBoxAdapter(child: _buildInputArea(theme)),

          // 输出区域
          SliverToBoxAdapter(child: _buildOutputArea(context, theme)),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildModeSelector(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 12, bottom: 0),
      child: Row(
        children: [
          FilterChip(
            selected: _mode == '文言 → 白话',
            onSelected: (_) {
              setState(() {
                _mode = '文言 → 白话';
                _convert();
              });
            },
            label: const Text('文言 → 白话'),
            selectedColor: _accentColor.withValues(alpha: 0.12),
            checkmarkColor: _accentColor,
            side: BorderSide(
              color: _mode == '文言 → 白话'
                  ? _accentColor.withValues(alpha: 0.3)
                  : theme.textHint.withValues(alpha: 0.1),
            ),
            labelStyle: TextStyle(
              color: _mode == '文言 → 白话' ? _accentColor : theme.textSecondary,
              fontWeight: _mode == '文言 → 白话'
                  ? FontWeight.w600
                  : FontWeight.w400,
              fontSize: 13,
            ),
            backgroundColor: theme.cardColor,
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: _mode == '白话 → 文言',
            onSelected: (_) {
              setState(() {
                _mode = '白话 → 文言';
                _convert();
              });
            },
            label: const Text('白话 → 文言'),
            selectedColor: _accentColor.withValues(alpha: 0.12),
            checkmarkColor: _accentColor,
            side: BorderSide(
              color: _mode == '白话 → 文言'
                  ? _accentColor.withValues(alpha: 0.3)
                  : theme.textHint.withValues(alpha: 0.1),
            ),
            labelStyle: TextStyle(
              color: _mode == '白话 → 文言' ? _accentColor : theme.textSecondary,
              fontWeight: _mode == '白话 → 文言'
                  ? FontWeight.w600
                  : FontWeight.w400,
              fontSize: 13,
            ),
            backgroundColor: theme.cardColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 16, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '输入文本',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_inputController.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _inputController.clear();
                    _convert();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.clear, size: 16, color: theme.textHint),
                        const SizedBox(width: 4),
                        Text(
                          '清空',
                          style: QTextStyles.labelSmall.copyWith(
                            color: theme.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          QTextField(
            label: '',
            hint: '输入要转换的文本...',
            maxLines: 5,
            controller: _inputController,
            onChanged: (_) => _convert(),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputArea(BuildContext context, QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 16, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '转换结果',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_output.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _output));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('已复制到剪贴板'),
                        duration: Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy, size: 16, color: _accentColor),
                        const SizedBox(width: 4),
                        Text(
                          '复制',
                          style: QTextStyles.labelSmall.copyWith(
                            color: _accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _accentColor.withValues(alpha: 0.1)),
            ),
            child: SelectableText(
              _output.isEmpty ? '转换结果将显示在这里' : _output,
              style: QTextStyles.bodyLarge.copyWith(
                color: _output.isEmpty ? theme.textHint : theme.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
