import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/filetransfer_state.dart';

/// 地址页：显示 HTTP 服务地址，复制给电脑
class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<FileTransferState>();
    final accent = theme.primaryColor;
    final address = state.serverAddress;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Column(
        children: [
          QAppHeader.gradient(
            icon: Icons.near_me_rounded,
            title: '文件传输助手',
            subtitle: '手机 ↔ 电脑 跨端文件传输',
            iconGradient: theme.gradientColors,
            backgroundGradient: [
              accent.withValues(alpha: 0.06),
              theme.backgroundColor,
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: QSpacing.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStatus(theme, state.isRunning),
                  const SizedBox(height: 20),
                  _buildAddressCard(context, theme, accent, address),
                  const SizedBox(height: 20),
                  _buildHint(theme, accent),
                  const SizedBox(height: 20),
                  _buildFeatureList(theme, accent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(QThemeData theme, bool running) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: (running ? theme.successColor : theme.errorColor)
            .withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: running ? theme.successColor : theme.errorColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            running ? '服务已启动' : '服务未启动',
            style: QTextStyles.bodyMedium.copyWith(
              color: running ? theme.successColor : theme.errorColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(
    BuildContext context,
    QThemeData theme,
    Color accent,
    String address,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.link_rounded, color: accent, size: 20),
              const SizedBox(width: 8),
              Text(
                '服务地址',
                style: QTextStyles.labelMedium.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(
              address.isEmpty ? '启动中...' : address,
              style: QTextStyles.headlineSmall.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.copy_rounded,
                  label: '复制地址',
                  onTap: () => _copy(context, address),
                  accent: accent,
                  theme: theme,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  icon: Icons.refresh_rounded,
                  label: '重新检测',
                  onTap: () async {
                    await context.read<FileTransferState>().refresh();
                  },
                  accent: accent,
                  theme: theme,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHint(QThemeData theme, Color accent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone_iphone_rounded, color: accent, size: 18),
              const SizedBox(width: 8),
              Text(
                '使用方法',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '1. 电脑与手机连同一个 Wi-Fi\n'
            '2. 复制上面的地址到电脑浏览器打开\n'
            '3. 网页可上传文件到手机，也可下载手机发送区的文件',
            style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureList(QThemeData theme, Color accent) {
    final items = [
      ('双向传输', '电脑传手机 / 手机传电脑'),
      ('批量多文件', '一次选多个文件，支持拖拽'),
      ('大文件续传', '分块传输，断点续传'),
      ('即传即弃', '传完即用，不保留历史'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '核心能力',
          style: QTextStyles.titleMedium.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ...items.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: theme.successColor, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.$1,
                          style: QTextStyles.bodyMedium.copyWith(
                            color: theme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          e.$2,
                          style: QTextStyles.bodySmall.copyWith(
                            color: theme.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  void _copy(BuildContext context, String address) {
    Clipboard.setData(ClipboardData(text: address));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已复制：$address')),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color accent;
  final QThemeData theme;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.accent,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accent, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: QTextStyles.bodyMedium.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
