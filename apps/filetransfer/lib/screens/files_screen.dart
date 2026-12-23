import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/filetransfer_state.dart';

/// 接收文件管理页：浏览手机接收到的文件，分享/删除/打开
class FilesScreen extends StatelessWidget {
  const FilesScreen({super.key});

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
            icon: Icons.download_rounded,
            title: '接收文件',
            subtitle: '电脑上传到手机的文件',
            iconGradient: theme.gradientColors,
            backgroundGradient: [
              accent.withValues(alpha: 0.06),
              theme.backgroundColor,
            ],
            actions: [
              IconButton(
                icon:
                    Icon(Icons.folder_open_rounded, color: theme.textPrimary),
                onPressed: () => state.openReceivedInFilesApp(),
              ),
            ],
          ),
          Expanded(
            child: state.receivedFiles.isEmpty
                ? _EmptyState(accent: accent, theme: theme)
                : ListView.builder(
                    padding: QSpacing.pagePadding,
                    itemCount: state.receivedFiles.length,
                    itemBuilder: (ctx, i) {
                      final file = state.receivedFiles[i];
                      return _FileCard(
                        name: file['name'] as String,
                        size: file['size'] as int,
                        state: state,
                        theme: theme,
                        accent: accent,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  final String name;
  final int size;
  final FileTransferState state;
  final QThemeData theme;
  final Color accent;

  const _FileCard({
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
            child: Icon(Icons.insert_drive_file_rounded,
                color: accent, size: 22),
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
            icon: Icon(Icons.share_rounded, color: accent, size: 20),
            onPressed: () => state.shareReceived(name),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded,
                color: theme.errorColor.withValues(alpha: 0.7), size: 20),
            onPressed: () => state.deleteReceived(name),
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
          Icon(Icons.download_outlined,
              size: 56, color: accent.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            '还没有接收文件',
            style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            '在电脑浏览器上传文件后会出现在这里',
            style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }
}
