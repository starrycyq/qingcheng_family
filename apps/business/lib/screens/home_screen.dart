import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../core/business_core.dart';
import '../models/generation_state.dart';
import '../providers/business_provider.dart';
import '../widgets/mode_selector.dart';
import '../widgets/output_display.dart';
import 'settings_screen.dart';
import 'template_library_screen.dart';
import 'history_screen.dart';
import 'ai_watch_world_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _sendMessage(BusinessProvider provider) {
    final message = _inputController.text.trim();
    if (message.isEmpty || provider.isGenerating) return;

    provider.communicatorChat(message);
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BusinessProvider>(context);

    return Scaffold(
      backgroundColor: BusinessColors.background,
      appBar: AppBar(
        backgroundColor: BusinessColors.surface,
        elevation: 0,
        title: Text(
          provider.stepTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: '历史记录',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          if (provider.currentStep != FlowStep.communicator)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              tooltip: '返回上一步',
              onPressed: provider.isGenerating ? null : () => provider.goBack(),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'API 设置',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              await Provider.of<BusinessProvider>(
                context,
                listen: false,
              ).initializeSettings();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: '重新开始',
            onPressed: () => provider.resetAll(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // 模板库入口
          _buildTemplateLibraryBanner(),
          // AI 看世界入口
          _buildAIWatchWorldBanner(),
          // 进度指示器
          _buildStepIndicator(provider),

          // 主内容区
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 步骤说明
                      _buildStepDescription(provider),
                      const SizedBox(height: 24),

                      // 步骤 1：大师模式选择（仅在大师步骤显示）
                      if (provider.currentStep == FlowStep.master) ...[
                        ModeSelector(
                          currentMode: provider.currentMode,
                          onModeSelected: (mode) => provider.setMode(mode),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // 对话历史（仅在沟通师步骤显示）
                      if (provider.currentStep == FlowStep.communicator)
                        _buildChatHistory(provider),

                      // 输出展示
                      if (provider.currentOutput.isNotEmpty ||
                          provider.isGenerating)
                        OutputDisplay(
                          content: provider.currentOutput,
                          isGenerating: provider.isGenerating,
                          errorMessage: provider.errorMessage.isNotEmpty
                              ? provider.errorMessage
                              : null,
                          onCopy:
                              provider.currentOutput.isNotEmpty &&
                                  !provider.isGenerating
                              ? () {
                                  Clipboard.setData(
                                    ClipboardData(text: provider.currentOutput),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('已复制到剪贴板'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              : null,
                        ),

                      const SizedBox(height: 24),

                      // 操作按钮
                      _buildActionButtons(provider),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(BusinessProvider provider) {
    final steps = [
      (Icons.chat_rounded, '沟通师', FlowStep.communicator),
      (Icons.theater_comedy_rounded, '大师', FlowStep.master),
      (Icons.auto_fix_high_rounded, '精修师', FlowStep.editor),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      color: BusinessColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: steps.asMap().entries.map((entry) {
          final index = entry.key;
          final (icon, label, step) = entry.value;
          final isActive = provider.currentStep == step;
          final isPast = step.index < provider.currentStep.index;

          return Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? BusinessColors.primary.withValues(alpha: 0.2)
                      : isPast
                      ? BusinessColors.success.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? BusinessColors.primary
                        : isPast
                        ? BusinessColors.success
                        : BusinessColors.border,
                    width: isActive ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: isActive
                          ? BusinessColors.primary
                          : isPast
                              ? BusinessColors.success
                              : BusinessColors.textTertiary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isActive
                            ? BusinessColors.textPrimary
                            : isPast
                            ? BusinessColors.success
                            : BusinessColors.textTertiary,
                      ),
                    ),
                    if (isPast) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check_circle,
                        size: 14,
                        color: BusinessColors.success,
                      ),
                    ],
                  ],
                ),
              ),
              if (index < steps.length - 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: isPast || isActive
                        ? BusinessColors.primary
                        : BusinessColors.textTertiary,
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTemplateLibraryBanner() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TemplateLibraryScreen(
              onTemplateSelected: (template) {
                // 选中模板后，将提示词填入输入框
                _inputController.text = template.prompt;
                // 提示用户
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('已使用模板：${template.title}，点击发送即可生成'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: BusinessColors.success,
                  ),
                );
              },
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: BusinessColors.happyGradient,
          borderRadius: QRadii.cardRadius(),
          boxShadow: [
            BoxShadow(
              color: BusinessColors.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.description_rounded, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '文案模板库',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '朋友圈 · 小红书 · 抖音 · 电商... 一键套用',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIWatchWorldBanner() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AIWatchWorldScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: BusinessColors.creativeGradient,
          borderRadius: QRadii.cardRadius(),
          boxShadow: [
            BoxShadow(
              color: BusinessColors.secondary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.travel_explore_rounded, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI 看世界',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '随机主题，看 AI 如何瞎吹',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepDescription(BusinessProvider provider) {
    String title;
    String description;
    String inputHint;

    switch (provider.currentStep) {
      case FlowStep.communicator:
        title = '沟通师帮你梳理需求';
        description = '告诉我你想做什么，我会帮你理清思路，然后请大师来创作。';
        inputHint = '告诉我你想做什么？\n\n例如：我想为一个咖啡 App 写一段产品文案...';
        break;
      case FlowStep.master:
        title = '大师准备就绪';
        description = '选择大师风格，然后点击"开始创作"，大师会为你疯狂输出。';
        inputHint = '';
        break;
      case FlowStep.editor:
        title = '精修师帮你打磨文案';
        description = '精修师会对大师的文案进行精修优化，让它更完美。';
        inputHint = '';
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: BusinessColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: TextStyle(fontSize: 14, color: BusinessColors.textSecondary),
        ),
        if (inputHint.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: BusinessColors.inputBackground,
              borderRadius: QRadii.inputRadius(),
              border: Border.all(color: BusinessColors.border, width: 2),
            ),
            child: TextField(
              controller: _inputController,
              maxLines: 4,
              style: const TextStyle(
                fontSize: 16,
                color: BusinessColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: inputHint,
                hintStyle: const TextStyle(color: BusinessColors.textHint),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(20),
              ),
              onSubmitted: (_) {
                final provider = Provider.of<BusinessProvider>(
                  context,
                  listen: false,
                );
                _sendMessage(provider);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildChatHistory(BusinessProvider provider) {
    if (provider.communicatorMessages.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BusinessColors.surfaceLight,
        borderRadius: QRadii.cardRadius(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '对话记录',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: BusinessColors.textTertiary,
            ),
          ),
          const SizedBox(height: 8),
          ...provider.communicatorMessages.map((msg) {
            final isUser = msg['role'] == 'user';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isUser ? Icons.person_rounded : Icons.support_agent_rounded,
                    size: 16,
                    color: isUser
                        ? BusinessColors.primary
                        : BusinessColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      msg['content'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: isUser
                            ? BusinessColors.textPrimary
                            : BusinessColors.textSecondary,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BusinessProvider provider) {
    switch (provider.currentStep) {
      case FlowStep.communicator:
        // 发送按钮
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: provider.isGenerating
                    ? null
                    : () => _sendMessage(provider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BusinessColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: QRadii.buttonRadius(),
                  ),
                ),
                child: provider.isGenerating
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('沟通师正在思考...'),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send_rounded),
                          SizedBox(width: 8),
                          Text(
                            '发送',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (provider.canProceed) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => provider.confirmAndNext(),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text(
                    '确认，进入下一步 → 大师',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BusinessColors.success,
                    side: const BorderSide(
                      color: BusinessColors.success,
                      width: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );

      case FlowStep.master:
        // 大师生成按钮
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: provider.isGenerating
                    ? null
                    : () => provider.masterGenerate(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BusinessColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: QRadii.buttonRadius(),
                  ),
                ),
                child: provider.isGenerating
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('大师正在创作...'),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome_rounded),
                          SizedBox(width: 8),
                          Text(
                            '开始创作',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (provider.canProceed) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => provider.confirmAndNext(),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text(
                    '确认，进入下一步 → 精修师',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BusinessColors.success,
                    side: const BorderSide(
                      color: BusinessColors.success,
                      width: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );

      case FlowStep.editor:
        // 精修按钮
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: provider.isGenerating
                    ? null
                    : () => provider.editorRefine(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BusinessColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: QRadii.buttonRadius(),
                  ),
                ),
                child: provider.isGenerating
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('精修师正在打磨...'),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_fix_high_rounded),
                          SizedBox(width: 8),
                          Text(
                            '开始精修',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => provider.resetAll(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  '重新开始整个流程',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: BusinessColors.textSecondary,
                  side: const BorderSide(
                    color: BusinessColors.border,
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: QRadii.buttonRadius(),
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }
}
