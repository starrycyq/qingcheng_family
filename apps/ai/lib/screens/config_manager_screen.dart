import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:ai_sdk/ai_sdk.dart';
import '../config/brain_http_server.dart';
import '../state/brain_state.dart';

/// 配置管理页面
///
/// 显示 HTTP server 地址 + 当前配置 + POST 规范。
/// agent 在电脑上 POST 配置到地址，用户零操作。
class ConfigManagerScreen extends StatefulWidget {
  const ConfigManagerScreen({super.key});

  @override
  State<ConfigManagerScreen> createState() => _ConfigManagerScreenState();
}

class _ConfigManagerScreenState extends State<ConfigManagerScreen> {
  String _httpAddress = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await BrainHttpServer.start();
      if (!mounted) return;
      setState(() {
        _httpAddress = BrainHttpServer.address;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<BrainState>();
    final config = state.currentConfig;

    return Scaffold(
      appBar: AppBar(
        title: const Text('配置管理'),
        centerTitle: true,
        backgroundColor: theme.backgroundColor,
        surfaceTintColor: theme.backgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---- HTTP 服务地址 ----
          _section(theme, 'HTTP 服务地址'),
          const SizedBox(height: 8),
          _buildAddressCard(theme),
          const SizedBox(height: 24),

          // ---- 当前配置 ----
          _section(theme, '当前配置'),
          const SizedBox(height: 8),
          if (config != null) _buildConfigCard(theme, config)
          else _buildNoConfig(theme),
          const SizedBox(height: 24),

          // ---- POST 规范 ----
          _section(theme, 'POST /config 规范'),
          const SizedBox(height: 8),
          _buildSpecCard(theme),
          const SizedBox(height: 24),

          // ---- 说明 ----
          _section(theme, '使用说明'),
          const SizedBox(height: 8),
          _buildHelpCard(theme),
        ],
      ),
    );
  }

  Widget _section(QThemeData theme, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: theme.textPrimary,
      ),
    );
  }

  Widget _buildAddressCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wifi, color: theme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'brain 配置服务',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              _httpAddress,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'monospace',
                color: theme.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '电脑的 agent 用此地址 POST 配置：\n'
            '  curl -X POST $_httpAddress/config \\\n'
            '    -H "Content-Type: application/json" \\\n'
            '    -d \'{...配置 JSON...}\'',
            style: TextStyle(fontSize: 12, color: theme.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.receipt_long, color: theme.textHint, size: 14),
              const SizedBox(width: 4),
              Text(
                '已收到 ${BrainHttpServer.requestCount} 次请求',
                style: TextStyle(fontSize: 12, color: theme.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfigCard(QThemeData theme, AiConfig config) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _configRow(theme, '厂商', config.provider.displayName),
          _configRow(theme, '模型', config.model),
          _configRow(theme, '端点', config.baseUrl),
          _configRow(theme, 'API Key', '${config.apiKey.substring(0, 8)}...（已脱敏）'),
          if (config.systemPrompt != null)
            _configRow(theme, '系统提示', config.systemPrompt!),
        ],
      ),
    );
  }

  Widget _buildNoConfig(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.warningColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: theme.warningColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '未配置。让 agent POST 配置到此地址，或检查 HTTP 服务是否启动。',
              style: TextStyle(fontSize: 13, color: theme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _configRow(QThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: theme.textHint),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(fontSize: 13, color: theme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'POST /config 的 JSON 字段：',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textPrimary),
          ),
          const SizedBox(height: 8),
          _specItem(theme, 'provider', 'AiProviderType.name（openai/dashscope/deepseek/...）'),
          _specItem(theme, 'apiKey', 'string，API token'),
          _specItem(theme, 'model', 'string，模型名'),
          _specItem(theme, 'baseUrl', 'string，完整 chat completions 端点'),
          _specItem(theme, 'temperature', 'number，默认 0.7'),
          _specItem(theme, 'maxTokens', 'int，默认 4096'),
          _specItem(theme, 'systemPrompt', 'string?，可省略'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              '{\n'
              '  "provider": "openai",\n'
              '  "apiKey": "ms-xxxxx",\n'
              '  "model": "Qwen/Qwen2.5-7B-Instruct",\n'
              '  "baseUrl": "https://api-inference.modelscope.cn/v1/chat/completions",\n'
              '  "temperature": 0.7,\n'
              '  "maxTokens": 4096\n'
              '}',
              style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: theme.textPrimary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _specItem(QThemeData theme, String field, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('  "$field"', style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: theme.textPrimary)),
          const SizedBox(width: 8),
          Expanded(child: Text(desc, style: TextStyle(fontSize: 12, color: theme.textHint))),
        ],
      ),
    );
  }

  Widget _buildHelpCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '使用流程',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textPrimary),
          ),
          const SizedBox(height: 8),
          _helpItem(theme, '1', '打开本页面，agent 记住 HTTP 地址'),
          _helpItem(theme, '2', 'agent POST 配置到地址，brain 实时更新'),
          _helpItem(theme, '3', '配置立即生效，无需重启'),
          const SizedBox(height: 12),
          Text(
            '注意：brain 需在前台运行（HTTP 服务随 brain 启动）。'
            '同局域网下电脑的 agent 才能 POST 到此地址。',
            style: TextStyle(fontSize: 11, color: theme.textHint, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _helpItem(QThemeData theme, String num, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              num,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.primaryColor),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: theme.textSecondary))),
        ],
      ),
    );
  }
}
