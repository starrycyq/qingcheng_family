import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart' hide AspectRatio;
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/beauty_params.dart';
import '../state/light_color.dart';
import '../state/camera_state.dart';
import '../state/voice_state.dart';
import '../widgets/particle_painter.dart';

/// 魔镜页面 - 对齐手机自带相机交互
class MirrorScreen extends StatefulWidget {
  const MirrorScreen({super.key});
  @override
  State<MirrorScreen> createState() => _MirrorScreenState();
}

class _MirrorScreenState extends State<MirrorScreen>
    with TickerProviderStateMixin {
  Timer? _recordingTimer;
  Timer? _timerCountdown;
  int _timerRemaining = 0;
  int _recordingSeconds = 0;

  // 录制红点闪烁动画
  late AnimationController _blinkController;

  // 录像请求标志位（解决 startVideoRecording async 竞态）
  bool _recordingRequested = false;

  // 手势状态
  double _lastScale = 1.0;
  double _baseFlex = 5.0;
  double _brightnessStart = 0.0;
  double _brightnessY = 0.0;
  // 单指拖动状态
  Offset _dragStart = Offset.zero;
  bool _isHorizontalDrag = false;
  bool _isVerticalDrag = false;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    // 播放开场问候
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final voiceState = context.read<VoiceState>();
      voiceState.playOpenGreeting();
    });
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _recordingTimer?.cancel();
    _timerCountdown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<CameraState>();
    final voice = context.watch<VoiceState>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // 相机预览区域（占据大部分高度，向上延伸到顶部）
            Expanded(
              child: GestureDetector(
          onScaleStart: (d) {
            _baseFlex = state.cameraFlex;
            _lastScale = 1.0;
            if (d.pointerCount == 1) {
              _dragStart = d.focalPoint;
              _brightnessY = d.focalPoint.dy;
              _brightnessStart = state.lightIntensity;
              _isHorizontalDrag = false;
              _isVerticalDrag = false;
            }
          },
          onScaleUpdate: (d) {
            if (d.pointerCount >= 2) {
              // 双指缩放：调整相机区域高度比例
              _lastScale = d.scale;
              state.setCameraFlex((_baseFlex * _lastScale).clamp(3.0, 12.0));
            } else if (d.pointerCount == 1) {
              // 单指拖动：判断方向
              final delta = d.focalPoint - _dragStart;
              if (!_isHorizontalDrag && !_isVerticalDrag) {
                if (delta.dx.abs() > 8 || delta.dy.abs() > 8) {
                  if (delta.dx.abs() > delta.dy.abs()) {
                    _isHorizontalDrag = true;
                  } else {
                    _isVerticalDrag = true;
                  }
                }
              }
              if (_isVerticalDrag) {
                // 垂直拖动：调节补光亮度
                final dy = d.focalPoint.dy - _brightnessY;
                final intensity =
                    (_brightnessStart - dy / 200).clamp(0.0, 1.0);
                state.setLightIntensity(intensity);
              }
            }
          },
          onScaleEnd: (d) {
            if (_isHorizontalDrag &&
                d.velocity.pixelsPerSecond.dx.abs() > 100) {
              // 水平快速滑动：切换补光色
              final state = context.read<CameraState>();
              final colors = LightColor.values;
              final currentIdx = colors.indexOf(state.lightColor);
              if (d.velocity.pixelsPerSecond.dx > 0) {
                final nextIdx = (currentIdx + 1) % colors.length;
                state.setLightColor(colors[nextIdx]);
              } else {
                final prevIdx =
                    (currentIdx - 1 + colors.length) % colors.length;
                state.setLightColor(colors[prevIdx]);
              }
            }
            _isHorizontalDrag = false;
            _isVerticalDrag = false;
          },
          child: Column(
            children: [
              // 上方补光发光区
              _buildTopLightArea(state),
              // 中间相机画面（高度比例由双指缩放控制）
              Expanded(
                flex: state.cameraFlex.round(),
                child: Stack(
                  children: [
                    // 相机预览（cover 填满，裁两侧）
                    _buildCameraPreview(state, theme),

                    // 网格线
                    if (state.gridEnabled) _buildGridOverlay(),

                    // 计时器覆盖层
                    if (state.isTimerMode || _timerRemaining > 0)
                      _buildTimerOverlay(state),

                    // 录制指示器
                    if (state.isRecordingVideo) _buildRecordingIndicator(),

                    // 粒子动画（独立组件，自管理动画帧，不触发父级重建）
                    if (state.particleSystem.isActive)
                      ParticleAnimationWidget(
                        particleSystem: state.particleSystem,
                      ),

                    // 魔镜语音状态指示
                    if (voice.lastCue.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: _buildVoiceIndicator(voice),
                      ),

                    // 顶部工具栏
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: _buildTopBar(state, theme),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
              ),
            // 底部控制区（独立区域，也是补光发光区）
            _buildBottomControls(context, state, theme),
          ],
        ),
      ),
    );
  }

  // ===== 上方补光区（纯色铺满，无黑底，不发黑） =====
  Widget _buildTopLightArea(CameraState state) {
    final isLightOn = state.lightColor != LightColor.off &&
        state.lightIntensity > 0;
    return Expanded(
      flex: 1,
      child: Container(
        color: isLightOn ? _lightBgColor(state) : Colors.black,
      ),
    );
  }

  /// 当前补光色（纯亮色，强度控制 alpha 透明度，不发黑）
  Color _lightColor(CameraState state) {
    return state.lightColor.color;
  }

  /// 补光透明度（强度=alpha，低强度淡出，高强度纯亮）
  double _lightAlpha(CameraState state) {
    return state.lightIntensity.clamp(0.0, 1.0);
  }

  /// 补光区背景色：补光色与白色混合，强度控制比例
  /// 低强度→偏白，高强度→纯补光色，始终亮色不发黑
  Color _lightBgColor(CameraState state) {
    final c = state.lightColor.color;
    final t = state.lightIntensity.clamp(0.0, 1.0);
    return Color.fromARGB(
      255,
      (c.r * t * 255 + 255 * (1 - t)).round().clamp(0, 255),
      (c.g * t * 255 + 255 * (1 - t)).round().clamp(0, 255),
      (c.b * t * 255 + 255 * (1 - t)).round().clamp(0, 255),
    );
  }

  /// 控制区文字/图标颜色：补光开时根据底色亮度选黑/白，补光关时白
  Color _contentColor(CameraState state) {
    final isLightOn = state.lightColor != LightColor.off &&
        state.lightIntensity > 0;
    if (!isLightOn) return Colors.white;
    final bg = _lightBgColor(state);
    final luminance = 0.299 * bg.r + 0.587 * bg.g + 0.114 * bg.b;
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }

  /// 控制区次要文字颜色（半透明）
  Color _contentColorSecondary(CameraState state) {
    final c = _contentColor(state);
    return c == Colors.white
        ? Colors.white.withValues(alpha: 0.7)
        : Colors.black.withValues(alpha: 0.6);
  }

  // ===== 相机预览（cover 填满中间区域，不留黑边） =====
  Widget _buildCameraPreview(CameraState state, QThemeData theme) {
    if (state.hasCamera &&
        state.isCameraInitialized &&
        state.controller != null) {
      final controller = state.controller!;
      final previewSize = controller.value.previewSize;
      return Positioned.fill(
        child: Container(
          color: Colors.black,
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              // 竖屏下 CameraPreview 宽高比 = previewSize.height : previewSize.width
              width: previewSize?.height ?? 1,
              height: previewSize?.width ?? 1,
              child: ColorFiltered(
                colorFilter: state.currentColorFilter,
                child: CameraPreview(controller),
              ),
            ),
          ),
        ),
      );
    }

    // 模拟模式：全屏渐变背景
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.isCameraInitialized && !state.hasCamera)
                Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      child: Icon(
                        Icons.videocam_off,
                        size: 36,
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '未检测到摄像头',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                    Text(
                      '使用模拟模式',
                      style: QTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                )
              else ...[
                QPulse(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.face,
                      size: 48,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildBeautyInfoCard(state),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBeautyInfoCard(CameraState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            state.currentStyle?.icon ?? Icons.auto_awesome,
            size: 16,
            color: QColors.flameOrange,
          ),
          const SizedBox(width: 6),
          Text(
            state.currentStyle?.label ?? '自定义',
            style: QTextStyles.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${state.beautyIntensity}%',
            style: QTextStyles.labelSmall.copyWith(
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  // ===== 录制指示器 =====
  Widget _buildRecordingIndicator() {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _blinkController,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatDuration(_recordingSeconds),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ===== 魔镜语音状态指示器 =====
  Widget _buildVoiceIndicator(VoiceState voice) {
    return Center(
      child: AnimatedOpacity(
        opacity: voice.isPlaying ? 1.0 : 0.7,
        duration: const Duration(milliseconds: 200),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: QColors.flameOrange.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (voice.isPlaying) ...[
                _buildSoundWave(),
                const SizedBox(width: 8),
              ] else
                Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: QColors.flameOrangeLight,
                ),
              const SizedBox(width: 6),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      voice.currentActor.name,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: QColors.flameOrangeLight,
                      ),
                    ),
                    Text(
                      voice.lastCue,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildSoundWave() {
    const heights = [8.0, 14.0, 6.0, 12.0];
    return SizedBox(
      width: 14,
      height: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (i) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + i * 80),
            margin: const EdgeInsets.symmetric(horizontal: 1),
            width: 2,
            height: heights[i],
            decoration: BoxDecoration(
              color: QColors.flameOrangeLight,
              borderRadius: BorderRadius.circular(1),
            ),
          );
        }),
      ),
    );
  }

  // ===== 网格线 =====
  Widget _buildGridOverlay() {
    return Positioned.fill(child: CustomPaint(painter: _GridPainter()));
  }

  Widget _buildTimerOverlay(CameraState state) {
    final seconds = _timerRemaining > 0 ? _timerRemaining : state.timerSeconds;
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$seconds',
                style: const TextStyle(
                  fontSize: 96,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '秒后拍摄',
                style: QTextStyles.bodyLarge.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== 顶部工具栏 =====
  Widget _buildTopBar(CameraState state, QThemeData theme) {
    final voice = context.read<VoiceState>();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0.5), Colors.transparent],
        ),
      ),
      child: Row(
        children: [
          _buildTopIcon(
            icon: Icons.grid_4x4,
            active: state.gridEnabled,
            onTap: state.toggleGrid,
          ),
          const SizedBox(width: 6),
          _buildTopIcon(
            icon: Icons.timer,
            active: state.isTimerMode,
            onTap: () => _showTimerSheet(state),
          ),
          const Spacer(),
          _buildTopIcon(
            icon: Icons.volume_up,
            iconOff: Icons.volume_off,
            active: !voice.isMuted,
            onTap: () {
              voice.toggleMute();
            },
          ),
          const SizedBox(width: 6),
          _buildTopIcon(
            icon: Icons.flip_camera_android,
            active: false,
            onTap: state.toggleCamera,
          ),
        ],
      ),
    );
  }

  Widget _buildTopIcon({
    required IconData icon,
    IconData? iconOff,
    required bool active,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: active
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          active ? icon : (iconOff ?? icon),
          color: active ? QColors.flameOrange : Colors.white,
          size: 14,
        ),
      ),
    );
  }

  // ===== 底部控制区 =====
  Widget _buildBottomControls(
    BuildContext context,
    CameraState state,
    QThemeData theme,
  ) {
    final isLightOn = state.lightColor != LightColor.off &&
        state.lightIntensity > 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        // 纯色铺满，无黑底，不发黑
        color: isLightOn ? _lightBgColor(state) : Colors.black,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.06),
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 美颜强度滑块
          _buildIntensitySlider(state),
          const SizedBox(height: 1),

          // 美颜风格选择
          _buildStyleSelector(state),
          const SizedBox(height: 1),

          // 补光色卡
          _buildLightColorSelector(state),
          const SizedBox(height: 4),

          // 快门按钮 + 录像提示
          _buildShutterButton(state),
        ],
      ),
    );
  }

  Widget _buildIntensitySlider(CameraState state) {
    final iconColor = _contentColorSecondary(state);
    final textColor = _contentColor(state);
    return Row(
      children: [
        Icon(Icons.auto_awesome, size: 14, color: iconColor),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 1.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              activeTrackColor: QColors.flameOrange,
              inactiveTrackColor: iconColor.withValues(alpha: 0.3),
              thumbColor: textColor,
              overlayColor: QColors.flameOrange.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: state.beautyIntensity.toDouble(),
              min: 0,
              max: 100,
              onChanged: (v) => state.setBeautyIntensity(v.toInt()),
            ),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '${state.beautyIntensity}',
            style: TextStyle(
              fontSize: 11,
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildStyleSelector(CameraState state) {
    final textColor = _contentColor(state);
    final secColor = _contentColorSecondary(state);
    final bgOpacity = textColor == Colors.white ? 0.12 : 0.08;
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: BeautyStyle.values.map((style) {
          final isSelected = state.currentStyle == style;
          return GestureDetector(
            onTap: () => state.setStyle(style),
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? QColors.flameOrange
                        : textColor.withValues(alpha: bgOpacity),
                    border: Border.all(
                      color: isSelected
                          ? QColors.flameOrange
                          : textColor.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    style.icon,
                    size: 15,
                    color: isSelected ? Colors.white : secColor,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected ? QColors.flameOrange : secColor,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLightColorSelector(CameraState state) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: LightColor.values.map((color) {
          final isSelected = state.lightColor == color;
          return GestureDetector(
            onTap: () {
              state.setLightColor(color);
              context.read<VoiceState>().playColorVoice(color);
            },
            child: Container(
              width: 34,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color == LightColor.off
                          ? Colors.white.withValues(alpha: 0.1)
                          : color.color,
                      border: Border.all(
                        color: isSelected
                            ? QColors.flameOrange
                            : Colors.white.withValues(alpha: 0.2),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: color == LightColor.off
                        ? Icon(
                            color.icon,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.5),
                          )
                        : null,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    color.label,
                    style: TextStyle(
                      fontSize: 7,
                      color: isSelected
                          ? QColors.flameOrange
                          : Colors.white.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildShutterButton(CameraState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            if (!state.isRecordingVideo) {
              _onTakePhoto(context, state);
            }
          },
          onLongPressStart: (_) {
            if (!_recordingRequested) {
              _onRecordingStart(state);
            }
          },
          onLongPressEnd: (_) {
            if (_recordingRequested) {
              _onRecordingEnd(state);
            }
          },
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: state.isRecordingVideo
                    ? const Color(0xFFFF4444)
                    : Colors.white,
                width: 3,
              ),
              color: state.isRecordingVideo
                  ? const Color(0xFFFF4444).withValues(alpha: 0.3)
                  : Colors.white.withValues(alpha: 0.2),
            ),
            child: Center(
              child: state.isRecordingVideo
                  ? Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4444),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    )
                  : Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          state.isRecordingVideo ? '松开停止' : '长按录像',
          style: TextStyle(
            fontSize: 10,
            color: state.isRecordingVideo
                ? const Color(0xFFFF4444)
                : _contentColorSecondary(state),
          ),
        ),
      ],
    );
  }

  // ===== 拍照 =====
  void _onTakePhoto(BuildContext context, CameraState state) async {
    final size = MediaQuery.of(context).size;
    final types = ParticleType.values;
    final type = state.preferredParticleType ??
        types[DateTime.now().millisecond % types.length];
    state.emitParticles(type, x: size.width / 2, y: size.height / 2);

    await state.takePhoto();

    // 语音反馈 + 彩蛋
    final voiceState = context.read<VoiceState>();
    voiceState.playPhotoVoice();
    voiceState.playEasterEgg();
  }

  // ===== 视频录制 =====
  void _onRecordingStart(CameraState state) {
    _recordingRequested = true;
    _startRecordingAsync(state);
  }

  Future<void> _startRecordingAsync(CameraState state) async {
    final success = await state.startVideoRecording();
    if (!success || !mounted) {
      _recordingRequested = false;
      return;
    }
    // 用户在 startVideoRecording 期间就松手了，立即停止
    if (!_recordingRequested) {
      await state.stopVideoRecording();
      return;
    }
    _recordingSeconds = 0;
    _blinkController.repeat(reverse: true);
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _recordingSeconds++;
      setState(() {});
    });
    setState(() {});
  }

  void _onRecordingEnd(CameraState state) {
    if (!_recordingRequested) return;
    _recordingRequested = false;
    _stopRecordingAsync(state);
  }

  Future<void> _stopRecordingAsync(CameraState state) async {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _blinkController.stop();
    final videoPath = await state.stopVideoRecording();
    _recordingSeconds = 0;
    setState(() {});

    if (videoPath != null && mounted) {
      final voiceState = context.read<VoiceState>();
      voiceState.playPhotoVoice();
    }
  }

  // ===== 弹窗 =====
  void _showTimerSheet(CameraState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1a1a2e),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '定时拍摄',
                style: QTextStyles.titleLarge.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [3, 5, 10].map((s) {
                  final selected =
                      state.timerSeconds == s && state.isTimerMode;
                  return GestureDetector(
                    onTap: () {
                      state.setTimerSeconds(s);
                      if (!state.isTimerMode) state.toggleTimer();
                      _startTimerCountdown(s);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? QColors.flameOrange
                            : Colors.white.withValues(alpha: 0.1),
                        border: Border.all(
                          color: selected
                              ? QColors.flameOrange
                              : Colors.white.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${s}s',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              if (state.isTimerMode)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      state.toggleTimer();
                      _timerCountdown?.cancel();
                      _timerRemaining = 0;
                      Navigator.pop(ctx);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '关闭定时',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _startTimerCountdown(int seconds) {
    _timerRemaining = seconds;
    final state = context.read<CameraState>();
    _timerCountdown?.cancel();
    _timerCountdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      _timerRemaining--;
      if (_timerRemaining <= 0) {
        timer.cancel();
        _timerRemaining = 0;
        state.toggleTimer();
        _onTakePhoto(context, state);
      }
      setState(() {});
    });
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 0.5;
    final w = size.width / 3;
    final h = size.height / 3;
    for (var i = 1; i < 3; i++) {
      canvas.drawLine(Offset(w * i, 0), Offset(w * i, size.height), paint);
      canvas.drawLine(Offset(0, h * i), Offset(size.width, h * i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
