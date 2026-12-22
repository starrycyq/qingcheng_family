import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:design/design.dart';

/// 配色转换页面
class ColorScreen extends StatefulWidget {
  const ColorScreen({super.key});

  @override
  State<ColorScreen> createState() => _ColorScreenState();
}

class _ColorScreenState extends State<ColorScreen> {
  static const _accentColor = Color(0xFFE91E63);

  static const _presetColors = <(String, int)>[
    ('经典红', 0xFFF44336),
    ('经典橙', 0xFFFF9800),
    ('经典黄', 0xFFFFEB3B),
    ('经典绿', 0xFF4CAF50),
    ('经典青', 0xFF00BCD4),
    ('经典蓝', 0xFF2196F3),
    ('经典紫', 0xFF9C27B0),
    ('经典粉', 0xFFE91E63),
    ('深灰', 0xFF424242),
    ('纯白', 0xFFFFFFFF),
    ('纯黑', 0xFF000000),
    ('中国红', 0xFFE60000),
    ('朱砂', 0xFFFF4C00),
    ('杏黄', 0xFFFF8C00),
    ('鹅黄', 0xFFFFF143),
    ('柳绿', 0xFF7BCFA6),
    ('竹青', 0xFF789262),
    ('靛蓝', 0xFF064279),
    ('黛紫', 0xFF574266),
    ('月白', 0xFFD6ECF0),
    ('玄色', 0xFF622A1D),
  ];

  String _hex = '#3B82F6';
  int _r = 59;
  int _g = 130;
  int _b = 246;
  int _selectedColor = 0xFF3B82F6;
  Uint8List? _selectedImageBytes;
  ui.Image? _decodedImage;
  final _imageKey = GlobalKey();
  List<int> _colorHistory = [];
  final _hexController = TextEditingController(text: '#3B82F6');

  @override
  void dispose() {
    _hexController.dispose();
    _decodedImage?.dispose();
    super.dispose();
  }

  void _setColor(int color) {
    setState(() {
      _selectedColor = color;
      _r = (color >> 16) & 0xFF;
      _g = (color >> 8) & 0xFF;
      _b = color & 0xFF;
      final newHex =
          '#${_r.toRadixString(16).padLeft(2, '0').toUpperCase()}${_g.toRadixString(16).padLeft(2, '0').toUpperCase()}${_b.toRadixString(16).padLeft(2, '0').toUpperCase()}';
      if (_hex != newHex) {
        _hex = newHex;
        _hexController.text = _hex;
      }
      if (!_colorHistory.contains(color)) {
        _colorHistory = [color, ..._colorHistory].take(10).toList();
      }
    });
  }

  void _onHexChanged(String value) {
    _hex = value;
    final clean = value.replaceFirst('#', '');
    if (clean.length == 6) {
      final parsed = int.tryParse(clean, radix: 16);
      if (parsed != null) {
        final color = parsed | 0xFF000000;
        if (color != _selectedColor) {
          _setColor(color);
        }
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final bytes = result.files.first.bytes;
        if (bytes != null) {
          setState(() {
            _selectedImageBytes = bytes;
            _decodedImage = null;
          });
          final codec = await ui.instantiateImageCodec(bytes);
          final frame = await codec.getNextFrame();
          setState(() {
            _decodedImage = frame.image;
          });
        }
      }
    } catch (_) {
      // 忽略选取失败
    }
  }

  void _onImageTap(Offset localPosition) async {
    if (_decodedImage == null) return;

    final renderBox =
        _imageKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;
    final imgW = _decodedImage!.width.toDouble();
    final imgH = _decodedImage!.height.toDouble();

    final x = (localPosition.dx * imgW / size.width)
        .round()
        .clamp(0, _decodedImage!.width - 1);
    final y = (localPosition.dy * imgH / size.height)
        .round()
        .clamp(0, _decodedImage!.height - 1);

    final byteData =
        await _decodedImage!.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) return;

    final offset = (y * _decodedImage!.width + x) * 4;
    final r = byteData.getUint8(offset);
    final g = byteData.getUint8(offset + 1);
    final b = byteData.getUint8(offset + 2);

    _setColor((0xFF << 24) | (r << 16) | (g << 8) | b);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.palette,
              title: '配色转换',
              subtitle: '从图片取色 / 手动调整 / 预设选择',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFFF06292)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 4)),
          SliverToBoxAdapter(
            child: Padding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 颜色预览
                  _buildColorPreview(),
                  const SizedBox(height: 12),

                  // HEX 输入
                  _buildHexInput(theme),
                  const SizedBox(height: 16),

                  // RGB 滑块
                  _buildRgbSliders(theme),

                  // 图片取色
                  if (_selectedImageBytes != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    _buildImagePicker(theme),
                  ],

                  // 预设颜色
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  _buildPresetColors(theme),

                  // 颜色历史
                  if (_colorHistory.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildColorHistory(theme),
                  ],
                ],
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildColorPreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: 80,
        color: Color(_selectedColor),
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.image, size: 20, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHexInput(QThemeData theme) {
    return QTextField(
      label: 'HEX 颜色代码',
      hint: '#000000',
      controller: _hexController,
      onChanged: _onHexChanged,
      suffix: GestureDetector(
        onTap: () {
          Clipboard.setData(ClipboardData(text: _hex));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已复制到剪贴板'),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        child: const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.copy, size: 20, color: _accentColor),
        ),
      ),
    );
  }

  Widget _buildRgbSliders(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RGB 调节',
          style: QTextStyles.labelLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        _buildSlider(
          'R',
          _r,
          Colors.red,
          (v) =>
              _setColor((0xFF << 24) | (v.toInt() << 16) | (_g << 8) | _b),
        ),
        _buildSlider(
          'G',
          _g,
          const Color(0xFF4CAF50),
          (v) =>
              _setColor((0xFF << 24) | (_r << 16) | (v.toInt() << 8) | _b),
        ),
        _buildSlider(
          'B',
          _b,
          Colors.blue,
          (v) =>
              _setColor((0xFF << 24) | (_r << 16) | (_g << 8) | v.toInt()),
        ),
      ],
    );
  }

  Widget _buildSlider(
    String label,
    int value,
    Color color,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: Text(
            label,
            style: QTextStyles.labelLarge.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            onChanged: onChanged,
            min: 0,
            max: 255,
            activeColor: color,
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$value',
            style: QTextStyles.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Row(
              children: [
                Icon(Icons.touch_app, size: 18, color: _accentColor),
                const SizedBox(width: 4),
                Text(
                  '点击图片取色',
                  style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() {
                _selectedImageBytes = null;
                _decodedImage = null;
              }),
              child: Text(
                '关闭',
                style: QTextStyles.labelSmall.copyWith(color: _accentColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTapDown: (details) => _onImageTap(details.localPosition),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              key: _imageKey,
              width: double.infinity,
              height: 120,
              color: theme.cardColor,
              child: _selectedImageBytes != null
                  ? Image.memory(
                      _selectedImageBytes!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 120,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetColors(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '预设颜色',
          style: QTextStyles.labelLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _presetColors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final (name, color) = _presetColors[index];
              return GestureDetector(
                onTap: () => _setColor(color),
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(color),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: theme.textHint.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      style: QTextStyles.labelSmall.copyWith(
                        color: theme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildColorHistory(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '最近使用',
          style: QTextStyles.labelLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _colorHistory.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _setColor(_colorHistory[index]),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(_colorHistory[index]),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: theme.textHint.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}