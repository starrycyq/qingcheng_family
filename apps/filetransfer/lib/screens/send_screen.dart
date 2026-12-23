import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/filetransfer_state.dart';

/// 发送区页：手机选文件放入发送区，电脑端可下载
class SendScreen extends StatelessWidget {
  const SendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<FileTransferState>();
    final accent = theme.primaryColor;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Column(
        children: [
          QAppHeader.gradient(
            icon: Icons.upload_rounded,
            title: '发送区',
            subtitle: '电脑端可下载这些文件',
            iconGradient: theme.gradientColors,
            backgroundGradient: [
              accent.withValues(alpha: 0.06),
              theme.backgroundColor,
            ],
            actions: [
              IconButton(
                icon: Icon(Icons.folder_open_rounded, color: theme.textPrimary),
                onPressed: () => state.openInFilesApp(),
              ),
            ],
          ),
          Expanded(
            child: state.sendFiles.isEmpty
                ? _EmptyState(accent: accent, theme: theme)
                : ListView.builder(
                    padding: QSpacing.pagePadding,
                    itemCount: state.sendFiles.length,
                    itemBuilder: (ctx, i) {
                      final file = state.sendFiles[i];
                      return _SendCard(
                        name: file['name'] as String,
                        size: file['size'] as int,
                        state: state,
                        theme: theme,
                        accent: accent,
                      );
                    },
                  ),
          ),
          if (state.sendFiles.isNotEmpty)
            SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  border: Border(
                    top: BorderSide(
                      color: theme.textHint.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _AddButton(
                        accent: accent,
                        theme: theme,
                        onTap: () => state.pickAndSendFiles(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _ClearButton(
                        accent: accent,
                        theme: theme,
                        onTap: () => state.clearSend(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SendCard extends StatelessWidget {
  final String name;
  final int size;
  final FileTransferState state;
  final QThemeData theme;
  final Color accent;

  const _SendCard({
    required this.name,
    required this.size,
    required this.state,
    required this.theme,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.cloud_upload_rounded, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _fmtSize(size),
                  style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded,
                color: theme.errorColor.withValues(alpha: 0.5), size: 18),
            onPressed: () => state.removeSendFile(name),
          ),
        ],
      ),
    );
  }

  String _fmtSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _EmptyState extends StatelessWidget {
  final Color accent;
  final QThemeData theme;

  const _EmptyState({required this.accent, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.08),
                  accent.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(56),
              border: Border.all(color: accent.withValues(alpha: 0.12)),
            ),
            child: Icon(Icons.add_circle_outline_rounded,
                size: 56, color: accent),
          ),
          const SizedBox(height: 20),
          Text(
            '放入文件到发送区',
            style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            '点击下方按钮选择文件，电脑端即可下载',
            style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final Color accent;
  final QThemeData theme;
  final VoidCallback onTap;

  const _AddButton({
    required this.accent,
    required this.theme,
    required this.onTap,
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: accent, size: 20),
              const SizedBox(width: 4),
              Text(
                '选择文件',
                style: QTextStyles.titleSmall.copyWith(color: accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  final Color accent;
  final QThemeData theme;
  final VoidCallback onTap;

  const _ClearButton({
    required this.accent,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: theme.errorColor.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_sweep_rounded,
                  color: theme.errorColor, size: 20),
              const SizedBox(width: 4),
              Text(
                '清空发送区',
                style: QTextStyles.titleSmall.copyWith(
                  color: theme.errorColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
