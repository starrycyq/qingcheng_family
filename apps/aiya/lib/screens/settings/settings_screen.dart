import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import '../../config/app_config.dart';
import '../../config/api_config.dart';
import '../../core/core.dart';

/// AI配置页面
///
/// 逻辑：AIYA 依赖 AI 能力才能工作。
/// - 检测到「清诚大脑」(brain) → AI 能力由大脑提供，隐藏手动 AI 配置项
/// - 未检测到大脑 → 显示大脑检测引导 + 手动 AI 配置项
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

enum _BrainStatus { loading, notFound, found }

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  final _storage = QingChengStorage.instance;
  final _ipc = IpcClient(appId: 'aiya', packageName: 'com.qingcheng.aiya');

  String? _selectedProviderId;
  String? _selectedModel;
  String _selectedLevel = 'gentle';
  bool _obscureApiKey = true;
  bool _isLoading = true;
  bool _isSaving = false;
  _BrainStatus _brainStatus = _BrainStatus.loading;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _detectBrain();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final providerId = _storage.getConfig('provider_id');
      final model = _storage.getConfig('model');
      final level = _storage.getConfig('roast_level');
      final apiKey = _storage.getConfig('api_key');

      if (!mounted) return;

      final validProviderId = providerId ?? 'deepseek';
      final provider = ApiConfig.getProvider(validProviderId);

      setState(() {
        _selectedProviderId = validProviderId;
        _selectedLevel = level ?? 'gentle';
        _apiKeyController.text = apiKey ?? '';

        if (provider != null &&
            model != null &&
            provider.models.contains(model)) {
          _selectedModel = model;
        } else if (provider != null) {
          _selectedModel = provider.defaultModel;
        } else {
          _selectedModel = null;
        }

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSnack('加载设置失败: $e', isError: true);
      }
    }
  }

  /// 检测清诚大脑是否已安装
  Future<void> _detectBrain() async {
    setState(() {
      _brainStatus = _BrainStatus.loading;
    });

    try {
      final installed = await _ipc.isAppInstalled('brain');
      if (!mounted) return;
      setState(() {
        _brainStatus = installed ? _BrainStatus.found : _BrainStatus.notFound;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _brainStatus = _BrainStatus.notFound;
      });
    }
  }

  Future<void> _saveSettings() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final providerId = _selectedProviderId ?? 'deepseek';
      final model = _selectedModel ?? '';
      final level = _selectedLevel;
      final apiKey = _apiKeyController.text;

      await _storage.setConfig('provider_id', providerId);
      await _storage.setConfig('model', model);
      await _storage.setConfig('roast_level', level);
      await _storage.setConfig('api_key', apiKey);

      if (mounted) {
        _showSnack('设置已保存');
      }
    } catch (e) {
      if (mounted) {
        _showSnack('保存失败: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    final theme = Provider.of<QThemeProvider>(context, listen: false).currentTheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: theme.textPrimary)),
        backgroundColor: isError ? theme.errorColor : theme.surfaceColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: theme.borderRadius),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// 是否需要显示手动 AI 配置项（未检测到大脑时）
  bool get _showManualConfig => _brainStatus != _BrainStatus.found;

  @override
  Widget build(BuildContext context) {
    return Consumer<QThemeProvider>(
      builder: (context, themeProvider, child) {
        final theme = themeProvider.currentTheme;

        if (_isLoading) {
          return Scaffold(
            backgroundColor: theme.backgroundColor,
            appBar: _buildAppBar(theme, showSave: false),
            body: Center(
              child: CircularProgressIndicator(color: theme.primaryColor),
            ),
          );
        }

        return Scaffold(
          backgroundColor: theme.backgroundColor,
          appBar: _buildAppBar(theme, showSave: true),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              QSpacing.md,
              QSpacing.sm,
              QSpacing.md,
              QSpacing.xl,
            ),
            children: [
              _buildBrainCard(theme),
              const SizedBox(height: QSpacing.sm),
              if (_showManualConfig) ...[
                _buildProviderCard(theme),
                const SizedBox(height: QSpacing.sm),
                _buildModelCard(theme),
                const SizedBox(height: QSpacing.sm),
                _buildApiKeyCard(theme),
                const SizedBox(height: QSpacing.sm),
              ],
              _buildLevelCard(theme),
              const SizedBox(height: QSpacing.sm),
              _buildAboutCard(theme),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(QThemeData theme, {required bool showSave}) {
    return AppBar(
      backgroundColor: theme.cardColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Icon(AppIcons.arrowBack, color: theme.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'AI配置',
        style: TextStyle(
          color: theme.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      centerTitle: true,
      actions: [
        if (showSave)
          _isSaving
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: QSpacing.md),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _saveSettings,
                  child: Text(
                    '保存',
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
      ],
    );
  }

  /// 大脑检测状态卡片
  Widget _buildBrainCard(QThemeData theme) {
    final isFound = _brainStatus == _BrainStatus.found;
    final isLoading = _brainStatus == _BrainStatus.loading;

    return Container(
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(QRadii.lg),
        border: Border.all(
          color: theme.primaryColor.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(QRadii.md),
            ),
            child: Icon(
              isLoading
                  ? AppIcons.search
                  : (isFound ? AppIcons.success : AppIcons.brain),
              color: theme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: QSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLoading
                      ? '正在检测清诚大脑...'
                      : (isFound ? '已连接清诚大脑' : '未检测到清诚大脑'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: QSpacing.xxs),
                Text(
                  isFound
                      ? 'AIYA 已自动连接家族 AI 中枢，AI 能力由大脑提供，无需手动配置。'
                      : 'AIYA 依赖 AI 能力才能工作。安装「清诚大脑」可自动连接家族 AI 中枢，无需手动配置；也可在下方自行填入 API 密钥。',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    height: 1.55,
                    color: theme.textSecondary,
                  ),
                ),
                if (!isFound && !isLoading)
                  Padding(
                    padding: const EdgeInsets.only(top: QSpacing.xs),
                    child: _buildRetryButton(theme),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetryButton(QThemeData theme) {
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(QRadii.sm),
      child: InkWell(
        onTap: _detectBrain,
        borderRadius: BorderRadius.circular(QRadii.sm),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: QSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadii.sm),
            border: Border.all(color: theme.textHint.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.refresh, size: 14, color: theme.primaryColor),
              const SizedBox(width: QSpacing.xxs),
              Text(
                '重新检测',
                style: TextStyle(
                  color: theme.primaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 通用配置卡片外壳
  Widget _buildCard(
    QThemeData theme, {
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        boxShadow: QShadows.warmSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: QSpacing.xxs),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: theme.textHint,
            ),
          ),
          const SizedBox(height: QSpacing.sm),
          child,
        ],
      ),
    );
  }

  /// AI 服务商
  Widget _buildProviderCard(QThemeData theme) {
    final providers = ApiConfig.getProviderList();
    final selected = _selectedProviderId != null
        ? ApiConfig.getProvider(_selectedProviderId!)
        : null;

    return _buildCard(
      theme,
      title: 'AI 服务商',
      subtitle: '选择你要使用的大模型',
      child: _buildDropdown<AIProvider>(
        theme,
        value: selected?.name ?? '请选择',
        items: providers,
        labelOf: (p) => p.name,
        onChanged: (provider) {
          setState(() {
            _selectedProviderId = provider.id;
            _selectedModel = provider.defaultModel;
          });
        },
      ),
    );
  }

  /// 模型选择
  Widget _buildModelCard(QThemeData theme) {
    final provider = _selectedProviderId != null
        ? ApiConfig.getProvider(_selectedProviderId!)
        : null;
    if (provider == null) return const SizedBox.shrink();

    return _buildCard(
      theme,
      title: '模型选择',
      subtitle: '不同模型能力和价格不同',
      child: _buildDropdown<String>(
        theme,
        value: _selectedModel ?? provider.defaultModel,
        items: provider.models,
        labelOf: (m) => m,
        onChanged: (model) {
          setState(() {
            _selectedModel = model;
          });
        },
      ),
    );
  }

  /// 通用自定义下拉
  Widget _buildDropdown<T>(
    QThemeData theme, {
    required String value,
    required List<T> items,
    required String Function(T) labelOf,
    required ValueChanged<T> onChanged,
  }) {
    return PopupMenuButton<T>(
      color: theme.cardColor,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QRadii.md),
      ),
      offset: const Offset(0, 4),
      itemBuilder: (context) => items
          .map(
            (item) => PopupMenuItem<T>(
              value: item,
              child: Text(
                labelOf(item),
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      onSelected: onChanged,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(QSpacing.sm),
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: theme.textHint.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(QRadii.md),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: theme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  /// API Key
  Widget _buildApiKeyCard(QThemeData theme) {
    final provider = _selectedProviderId != null
        ? ApiConfig.getProvider(_selectedProviderId!)
        : null;

    return _buildCard(
      theme,
      title: 'API Key',
      subtitle: provider != null
          ? '从 ${provider.keyHelpUrl} 获取'
          : '请先选择服务商',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.textHint.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(QRadii.md),
            ),
            child: TextField(
              controller: _apiKeyController,
              obscureText: _obscureApiKey,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 14,
                letterSpacing: 0.04 * 14,
              ),
              decoration: InputDecoration(
                hintText: provider?.keyPlaceholder ?? '请输入API Key',
                hintStyle: TextStyle(color: theme.textHint, fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: QSpacing.sm,
                  vertical: QSpacing.sm,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        _obscureApiKey ? AppIcons.visibility : AppIcons.visibilityOff,
                        size: 18,
                        color: theme.textSecondary,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureApiKey = !_obscureApiKey;
                        });
                      },
                    ),
                    IconButton(
                      icon: Icon(AppIcons.copy, size: 18, color: theme.textSecondary),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: _apiKeyController.text),
                        );
                        _showSnack('已复制到剪贴板');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (provider != null)
            Padding(
              padding: const EdgeInsets.only(top: QSpacing.xs),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: provider.keyHelpUrl));
                    _showSnack('已复制链接: ${provider.keyHelpUrl}');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppIcons.openInNew, size: 14, color: theme.primaryColor),
                        const SizedBox(width: QSpacing.xxs),
                        Text(
                          '如何获取API Key？',
                          style: TextStyle(
                            color: theme.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  /// 默认吐槽强度
  Widget _buildLevelCard(QThemeData theme) {
    final levels = <String, ({String label, String desc})>{
      'gentle': (label: '温和', desc: '温柔提醒，适合学习改进'),
      'sarcastic': (label: '阴阳怪气', desc: '有点刺，但能接受'),
      'deadly': (label: '致命暴击', desc: '不留情面，直击灵魂'),
    };

    return _buildCard(
      theme,
      title: '默认吐槽强度',
      subtitle: '可随时在对话中调整',
      child: Column(
        children: levels.entries.map((entry) {
          final isSelected = _selectedLevel == entry.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: QSpacing.xs),
            child: _buildRadioCard(
              theme,
              label: entry.value.label,
              desc: entry.value.desc,
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _selectedLevel = entry.key;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRadioCard(
    QThemeData theme, {
    required String label,
    required String desc,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected
          ? theme.primaryColor.withValues(alpha: 0.05)
          : theme.cardColor,
      borderRadius: BorderRadius.circular(QRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.md),
        child: Container(
          padding: EdgeInsets.all(isSelected ? 11 : QSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadii.md),
            border: Border.all(
              color: isSelected
                  ? theme.primaryColor
                  : theme.textHint.withValues(alpha: 0.25),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? theme.primaryColor : theme.cardColor,
                  border: isSelected
                      ? null
                      : Border.all(
                          color: theme.textHint.withValues(alpha: 0.4),
                          width: 2,
                        ),
                ),
                child: isSelected
                    ? Icon(AppIcons.success, size: 12, color: theme.surfaceColor)
                    : null,
              ),
              const SizedBox(width: QSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        height: 1.3,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                        color: theme.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 关于
  Widget _buildAboutCard(QThemeData theme) {
    return _buildCard(
      theme,
      title: '关于 AIYA',
      subtitle: AppConfig.sloganShort,
      child: Container(
        padding: const EdgeInsets.all(QSpacing.md),
        decoration: BoxDecoration(
          color: theme.textHint.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(QRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConfig.about,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.7,
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(height: QSpacing.sm),
            Text(
              '版本: ${AppConfig.version}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.4,
                color: theme.textHint,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
