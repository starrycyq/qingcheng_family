import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../config/brain_config_file.dart';
import '../state/brain_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _configLoaded = false;
  bool _configExists = false;
  String _configSummary = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final exists = await BrainConfigFile.exists();
      final state = context.read<BrainState>();
      final config = state.currentConfig;
      setState(() {
        _configExists = exists;
        _configLoaded = true;
        if (config != null) {
          _configSummary = '${config.provider.displayName} / ${config.model}';
        } else {
          _configSummary = '未检测到配置文件';
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final themeProvider = context.watch<QThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        centerTitle: true,
        backgroundColor: theme.backgroundColor,
        surfaceTintColor: theme.backgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---- 配置状态（配置由 agent 交付的 ai_config.json 提供，UI 不再手填）----
          _buildSectionHeader(theme, 'AI 配置'),
          const SizedBox(height: 8),
          _buildConfigStatusCard(theme),
          const SizedBox(height: 24),

          // ---- 主题 ----
          _buildSectionHeader(theme, '主题'),
          const SizedBox(height: 8),
          _buildThemeSelector(theme, themeProvider),
          const SizedBox(height: 24),

          // ---- 关于 ----
          _buildSectionHeader(theme, '关于'),
          const SizedBox(height: 8),
          _buildAboutCard(theme),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(QThemeData theme, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: theme.textPrimary,
      ),
    );
  }

  Widget _buildConfigStatusCard(QThemeData theme) {
    if (!_configLoaded) {
      return const SizedBox(height: 60, child: Center(child: CircularProgressIndicator()));
    }
    final hasConfig = _configExists;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasConfig
              ? theme.successColor.withValues(alpha: 0.4)
              : theme.warningColor.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasConfig ? Icons.check_circle : Icons.warning,
                color: hasConfig ? theme.successColor : theme.warningColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                hasConfig ? '配置已就绪' : '配置未设置',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: hasConfig ? theme.successColor : theme.warningColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hasConfig
                ? '当前配置：$_configSummary\n'
                    '配置来自 agent 交付的 ai_config.json，改配置请编辑该文件。'
                : '未检测到 ai_config.json。\n'
                    '请由 agent 在构建 app 时生成配置文档并随 app 一起交付，'
                    '或在 app documents 目录手动放置 ai_config.json。',
            style: TextStyle(fontSize: 13, color: theme.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelector(QThemeData theme, QThemeProvider themeProvider) {
    // 只展示四色品牌主题（新基调），废弃旧主题
    final themes = QThemes.brandThemes;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: themes.map((t) {
        final isSelected = themeProvider.themeId == t.id;
        return GestureDetector(
          onTap: () => themeProvider.setTheme(t.id),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: t.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? Border.all(color: theme.textPrimary, width: 2.5)
                      : null,
                  boxShadow: isSelected
                      ? QShadows.warmMd
                      : QShadows.warmSm,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 22)
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                t.name,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? theme.textPrimary : theme.textHint,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAboutCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.psychology,
                  size: 22,
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI 大脑',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                  Text(
                    'v1.0.0',
                    style: TextStyle(fontSize: 13, color: theme.textHint),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '家族生态的中枢 AI 网关。配置由 agent 交付的 ai_config.json 提供，'
            '为家族中所有应用提供统一的 AI 能力入口。',
            style: TextStyle(
              fontSize: 13,
              color: theme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
