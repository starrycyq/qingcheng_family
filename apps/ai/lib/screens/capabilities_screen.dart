import 'package:flutter/material.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';

class CapabilitiesScreen extends StatefulWidget {
  const CapabilitiesScreen({super.key});

  @override
  State<CapabilitiesScreen> createState() => _CapabilitiesScreenState();
}

class _CapabilitiesScreenState extends State<CapabilitiesScreen> {
  final CapabilityRegistry _registry = CapabilityRegistry.instance;
  List<FamilyAppInfo> _familyApps = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final discovery = IpcDiscovery(appId: 'brain');
      final apps = await discovery.discoverAll();
      if (mounted) {
        setState(() {
          _familyApps = apps;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final handlers = _registry.allHandlers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('能力中心'),
        centerTitle: true,
        backgroundColor: theme.backgroundColor,
        surfaceTintColor: theme.backgroundColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 本机能力
                  _buildSectionTitle(theme, '本机能力', '${handlers.length} 项'),
                  const SizedBox(height: 8),
                  if (handlers.isEmpty)
                    _buildEmptyCard(
                      theme,
                      '暂无注册的能力处理器',
                      Icons.extension_off_outlined,
                    )
                  else
                    ...handlers.map((h) => _buildCapabilityCard(theme, h)),

                  const SizedBox(height: 24),

                  // 家族应用
                  _buildSectionTitle(
                    theme,
                    '家族生态',
                    '${_familyApps.length} 个应用',
                  ),
                  const SizedBox(height: 8),
                  if (_error != null)
                    _buildErrorCard(theme)
                  else if (_familyApps.isEmpty)
                    _buildEmptyCard(
                      theme,
                      '尚未发现其他家族应用\n安装并打开清诚健康、清诚笔记等应用后\n它们会自动注册到家族生态',
                      Icons.hub_outlined,
                    )
                  else
                    ..._familyApps.map(
                      (app) => _buildFamilyAppCard(theme, app),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(QThemeData theme, String title, String subtitle) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: theme.textPrimary,
          ),
        ),
        const Spacer(),
        Text(subtitle, style: TextStyle(fontSize: 13, color: theme.textHint)),
      ],
    );
  }

  Widget _buildEmptyCard(QThemeData theme, String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: theme.textHint),
          const SizedBox(height: 12),
          Text(
            text,
            style: TextStyle(fontSize: 13, color: theme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.errorColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.errorColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: theme.errorColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(fontSize: 13, color: theme.errorColor),
            ),
          ),
          TextButton(onPressed: _loadData, child: const Text('重试')),
        ],
      ),
    );
  }

  Widget _buildCapabilityCard(QThemeData theme, CapabilityHandler handler) {
    final action = handler.identifier.action;
    final icon = _capabilityIcon(action);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: theme.primaryColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    handler.description,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'brain:${handler.identifier.action}',
                    style: TextStyle(fontSize: 12, color: theme.textHint),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: theme.textHint),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyAppCard(QThemeData theme, FamilyAppInfo app) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
          boxShadow: QShadows.warmSm,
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
                    color: theme.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _appIcon(app.appId),
                    size: 20,
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.displayLabel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: theme.textPrimary,
                        ),
                      ),
                      Text(
                        app.packageName,
                        style: TextStyle(fontSize: 11, color: theme.textHint),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.successColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '在线',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: theme.successColor,
                    ),
                  ),
                ),
              ],
            ),
            if (app.capabilities.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: app.capabilities.map((cap) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${cap.method}: ${cap.description}',
                      style: TextStyle(fontSize: 11, color: theme.primaryColor),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _capabilityIcon(String action) => switch (action) {
    'ask' => Icons.chat,
    'think' => Icons.psychology,
    'summarize' => Icons.summarize,
    'translate' => Icons.translate,
    'analyze' => Icons.analytics,
    'list_capabilities' => Icons.list,
    _ => Icons.extension,
  };

  IconData _appIcon(String appId) => switch (appId) {
    'brain' => Icons.psychology,
    'health' => Icons.favorite,
    'notes' => Icons.note,
    _ => Icons.apps,
  };
}
