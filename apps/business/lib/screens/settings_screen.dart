import 'package:flutter/material.dart';
import 'package:design/design.dart';
import 'package:provider/provider.dart';
import '../core/business_core.dart';
import '../providers/business_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _baseUrlController = TextEditingController();
  final TextEditingController _modelNameController = TextEditingController();
  bool _isTesting = false;
  String _testResult = '';
  bool _testSuccess = false;

  // 预设的国内 API 配置
  final List<_PresetApi> _presetApis = [
    _PresetApi(
      name: 'DeepSeek',
      baseUrl: 'https://api.deepseek.com/v1',
      modelName: 'deepseek-chat',
      icon: Icons.smart_toy_rounded,
      desc: '深度求索 - 国产大模型性价比之选',
    ),
    _PresetApi(
      name: '通义千问',
      baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
      modelName: 'qwen-plus',
      icon: Icons.auto_awesome_rounded,
      desc: '阿里云通义千问 - 中文理解能力强',
    ),
    _PresetApi(
      name: 'Kimi',
      baseUrl: 'https://api.moonshot.cn/v1',
      modelName: 'moonshot-v1-8k',
      icon: Icons.nightlight_rounded,
      desc: '月之暗面 Kimi - 长文本理解强',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final provider = Provider.of<BusinessProvider>(context, listen: false);
    _apiKeyController.text = provider.apiKey;
    _baseUrlController.text = provider.baseUrl;
    _modelNameController.text = provider.modelName;
  }

  void _selectPresetApi(int index) {
    final preset = _presetApis[index];
    setState(() {
      _baseUrlController.text = preset.baseUrl;
      _modelNameController.text = preset.modelName;
    });
    // 自动填充 API Key 提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已选择 ${preset.name}，请输入对应的 API Key'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: BusinessColors.info,
      ),
    );
  }

  Future<void> _testConnection() async {
    final provider = Provider.of<BusinessProvider>(context, listen: false);

    setState(() {
      _isTesting = true;
      _testResult = '';
    });

    final result = await provider.testConnectivity();

    setState(() {
      _isTesting = false;
      _testSuccess = result.success;
      _testResult = result.message;
    });
  }

  Future<void> _saveSettings() async {
    final apiKey = _apiKeyController.text.trim();
    final baseUrl = _baseUrlController.text.trim();
    final modelName = _modelNameController.text.trim();

    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入 API Key'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (baseUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入 Base URL'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (modelName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入模型名称'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final provider = Provider.of<BusinessProvider>(context, listen: false);
    await provider.saveSettings(
      apiKey: apiKey,
      baseUrl: baseUrl,
      modelName: modelName,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('设置已保存'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        backgroundColor: BusinessColors.surface,
        elevation: 0,
      ),
      backgroundColor: BusinessColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection('快速选择', [_buildPresetApiList()]),
            const SizedBox(height: 24),
            _buildSection('API 配置', [
              _buildTextField(
                label: 'API Key',
                controller: _apiKeyController,
                hintText: 'sk-...',
                obscureText: true,
                icon: Icons.key,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Base URL',
                controller: _baseUrlController,
                hintText: 'https://api.deepseek.com/v1',
                icon: Icons.link,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: '模型名称',
                controller: _modelNameController,
                hintText: 'deepseek-chat',
                icon: Icons.psychology,
              ),
            ]),
            const SizedBox(height: 24),
            _buildSection('连通性测试', [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _isTesting ? null : _testConnection,
                  icon: _isTesting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_tethering),
                  label: Text(_isTesting ? '测试中...' : '测试 API 连通性'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BusinessColors.info,
                    side: const BorderSide(
                      color: BusinessColors.info,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                  ),
                ),
              ),
              if (_testResult.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        (_testSuccess
                                ? BusinessColors.success
                                : BusinessColors.error)
                            .withValues(alpha: 0.1),
                    borderRadius: QRadii.buttonRadius(),
                    border: Border.all(
                      color:
                          (_testSuccess
                                  ? BusinessColors.success
                                  : BusinessColors.error)
                              .withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _testSuccess ? Icons.check_circle : Icons.error_outline,
                        color: _testSuccess
                            ? BusinessColors.success
                            : BusinessColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _testResult,
                          style: TextStyle(
                            color: _testSuccess
                                ? BusinessColors.success
                                : BusinessColors.error,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 24),
            _buildSection('操作', [
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BusinessColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                  ),
                  child: const Text(
                    '保存设置',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 24),
            _buildInfoCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetApiList() {
    return Column(
      children: _presetApis.asMap().entries.map((entry) {
        final index = entry.key;
        final preset = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => _selectPresetApi(index),
            borderRadius: QRadii.cardRadius(),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BusinessColors.surface,
                borderRadius: QRadii.cardRadius(),
                border: Border.all(color: BusinessColors.border, width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(preset.icon, size: 32, color: BusinessColors.primary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          preset.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: BusinessColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          preset.desc,
                          style: TextStyle(
                            fontSize: 12,
                            color: BusinessColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: BusinessColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BusinessColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: BusinessColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(
            fontSize: 16,
            color: BusinessColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: BusinessColors.textHint),
            prefixIcon: Icon(icon, color: BusinessColors.textTertiary),
            filled: true,
            fillColor: BusinessColors.inputBackground,
            border: OutlineInputBorder(
              borderRadius: QRadii.inputRadius(),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BusinessColors.surface.withValues(alpha: 0.5),
        borderRadius: QRadii.cardRadius(),
        border: Border.all(color: BusinessColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: BusinessColors.textTertiary,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                '提示',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: BusinessColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '• API Key 将安全地保存在本地\n'
            '• 支持 OpenAI 兼容的 API 接口\n'
            '• DeepSeek 性价比推荐，中文理解能力强\n'
            '• 通义千问适合中文场景\n'
            '• 建议先点击"测试连通性"确认配置正确',
            style: TextStyle(
              fontSize: 13,
              color: BusinessColors.textTertiary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetApi {
  final String name;
  final String baseUrl;
  final String modelName;
  final IconData icon;
  final String desc;

  const _PresetApi({
    required this.name,
    required this.baseUrl,
    required this.modelName,
    required this.icon,
    required this.desc,
  });
}
