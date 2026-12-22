import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../core/business_core.dart';
import '../models/generation_state.dart';
import '../providers/business_provider.dart';
import '../widgets/output_display.dart';

/// AI 看世界 - 随机主题吹牛
class AIWatchWorldScreen extends StatefulWidget {
  const AIWatchWorldScreen({super.key});

  @override
  State<AIWatchWorldScreen> createState() => _AIWatchWorldScreenState();
}

class _AIWatchWorldScreenState extends State<AIWatchWorldScreen> {
  bool _isGenerating = false;
  String _output = '';
  String _currentTopic = '';
  String _errorMessage = '';

  // 随机主题库
  final List<String> _topics = [
    '如何让猫成为世界主宰',
    '重新定义刷牙的体验',
    '为什么袜子总是丢一只',
    '创建一个反重力拖鞋公司',
    '用 AI 预测今天吃什么',
    '如何把白开水卖出茅台的价格',
    '证明你是公司里最忙的人',
    '如何用 PPT 改变人类命运',
    '创建一个让老板主动加薪的系统',
    '为什么需要给蚊子戴口罩',
    '如何优雅地在会议上摸鱼',
    '用区块链追踪外卖小哥的电动车',
    '如何把拖延症变成超能力',
    '创建一个让数学自动学会的 App',
    '为什么应该给 WiFi 信号买保险',
    '如何用元宇宙种菜',
    '证明你的键盘比别人的高级',
    '创建一个让闹钟变成奖励的机制',
    '如何让电梯学会社交',
    '用 AI 帮你写请假条',
    '如何把呼吸变成冥想体验',
    '创建一个让快递自己飞到你家的系统',
    '为什么需要给植物听音乐',
    '如何用 NFT 卖你家楼下的煎饼果子',
    '证明你的咖啡杯有情感',
  ];

  Future<void> _generateRandom() async {
    setState(() {
      _isGenerating = true;
      _errorMessage = '';
      _output = '';
      _currentTopic = _topics[Random().nextInt(_topics.length)];
    });

    final provider = Provider.of<BusinessProvider>(context, listen: false);

    // 随机选择一个大师模式
    final randomMode = MasterMode.all[Random().nextInt(MasterMode.all.length)];
    provider.setMode(randomMode);

    // 设置主题
    provider.startFlow();

    try {
      // 模拟沟通师输出
      provider.communicatorChat(_currentTopic);
      await Future.delayed(const Duration(milliseconds: 500));

      // 大师生成
      await provider.masterGenerate();

      setState(() {
        _output = provider.masterOutput;
        _isGenerating = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '生成失败：$e';
        _isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 看世界'),
        backgroundColor: BusinessColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: '换一个',
            onPressed: _isGenerating ? null : _generateRandom,
          ),
        ],
      ),
      backgroundColor: BusinessColors.background,
      body: Column(
        children: [
          // 顶部说明
          _buildHeader(),
          // 主内容
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: BusinessColors.happyGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.travel_explore_rounded, size: 28, color: Colors.white),
              SizedBox(width: 8),
              Text('AI 看世界', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '让 AI 用独特的视角看世界',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateRandom,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.casino_rounded),
              label: Text(_isGenerating ? '创作中...' : '随机生成'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: BusinessColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: QRadii.buttonRadius(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: BusinessColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                '出错了',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BusinessColors.error,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: BusinessColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_output.isEmpty && !_isGenerating) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 当前主题
          if (_currentTopic.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BusinessColors.surface,
                borderRadius: QRadii.cardRadius(),
                border: Border.all(color: BusinessColors.border, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '本期话题',
                    style: TextStyle(
                      fontSize: 12,
                      color: BusinessColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentTopic,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: BusinessColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          // 输出内容
          if (_output.isNotEmpty)
            OutputDisplay(
              content: _output,
              isGenerating: _isGenerating,
              onCopy: () {
                Clipboard.setData(ClipboardData(text: _output));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('已复制到剪贴板'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: BusinessColors.success,
                  ),
                );
              },
              onRetry: _generateRandom,
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: BusinessColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.travel_explore_rounded, size: 64, color: BusinessColors.primary),
          ),
          const SizedBox(height: 32),
          const Text(
            '点击"随机生成"开始',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BusinessColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'AI 会用独特的视角\n解读这个奇妙的世界',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: BusinessColors.textSecondary,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 40),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildExampleTag('猫统治世界'),
              _buildExampleTag('袜子失踪之谜'),
              _buildExampleTag('白开水变茅台'),
              _buildExampleTag('摸鱼超能力'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExampleTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: BusinessColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BusinessColors.border, width: 1),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}
