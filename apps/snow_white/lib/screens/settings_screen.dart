import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/voice_state.dart';
import '../state/camera_state.dart';
import '../state/light_color.dart';
import '../widgets/particle_painter.dart';

/// 设置页 - 魔镜语音互动与补光/粒子的核心配置入口
///
/// 对齐设计稿底部导航"设置"Tab，承载魔镜核心卖点的可配置项：
/// - 9 种语音角色选择 + 试听
/// - 语音静音
/// - 默认补光色
/// - 偏好粒子特效
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.auto_awesome,
              title: '魔镜设置',
              subtitle: '语音 · 补光 · 粒子特效',
              showBackButton: false,
              iconGradient: const [QColors.flameOrange, QColors.flameOrangeLight],
              backgroundGradient: [
                QColors.flameOrange.withValues(alpha: 0.08),
                theme.backgroundColor,
              ],
            ),
          ),

          // 语音角色
          SliverToBoxAdapter(
            child: _SectionCard(
              theme: theme,
              icon: Icons.record_voice_over,
              title: '语音角色',
              subtitle: '选择魔镜的说话音色，点击试听',
              child: Consumer<VoiceState>(
                builder: (ctx, voice, _) {
                  return _VoiceActorGrid(
                    theme: theme,
                    voice: voice,
                  );
                },
              ),
            ),
          ),

          // 语音静音
          SliverToBoxAdapter(
            child: _SectionCard(
              theme: theme,
              icon: Icons.volume_up,
              title: '语音互动',
              subtitle: '关闭后魔镜将不再说话',
              child: Consumer<VoiceState>(
                builder: (ctx, voice, _) {
                  return _SwitchRow(
                    theme: theme,
                    label: '开启魔镜语音',
                    value: !voice.isMuted,
                    activeText: voice.isPlaying ? '正在说话…' : '已开启',
                    inactiveText: '已静音',
                    onChanged: (_) => voice.toggleMute(),
                  );
                },
              ),
            ),
          ),

          // 默认补光色
          SliverToBoxAdapter(
            child: _SectionCard(
              theme: theme,
              icon: Icons.light_mode,
              title: '默认补光色',
              subtitle: '启动时默认使用的补光色',
              child: Consumer<CameraState>(
                builder: (ctx, cam, _) {
                  return _LightColorRow(theme: theme, camera: cam);
                },
              ),
            ),
          ),

          // 偏好粒子特效
          SliverToBoxAdapter(
            child: _SectionCard(
              theme: theme,
              icon: Icons.auto_fix_high,
              title: '拍照粒子特效',
              subtitle: '拍照后绽放的魔法特效',
              child: Consumer<CameraState>(
                builder: (ctx, cam, _) {
                  return _ParticleGrid(theme: theme, camera: cam);
                },
              ),
            ),
          ),

          // 关于
          SliverToBoxAdapter(
            child: _SectionCard(
              theme: theme,
              icon: Icons.info_outline,
              title: '关于白雪魔镜',
              subtitle: '以补光与语音互动为核心的美颜魔镜',
              child: _AboutBlock(theme: theme),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ==================== 语音角色网格 ====================

class _VoiceActorGrid extends StatelessWidget {
  final QThemeData theme;
  final VoiceState voice;
  const _VoiceActorGrid({required this.theme, required this.voice});

  @override
  Widget build(BuildContext context) {
    final groups = <VoiceGender, List<VoiceActor>>{
      VoiceGender.female: [],
      VoiceGender.male: [],
      VoiceGender.cantonese: [],
    };
    for (final a in VoiceActor.values) {
      groups[a.gender]!.add(a);
    }

    const groupLabel = {
      VoiceGender.female: '女声',
      VoiceGender.male: '男声',
      VoiceGender.cantonese: '粤语',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groups.entries.map((e) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                groupLabel[e.key]!,
                style: QTextStyles.labelMedium.copyWith(
                  color: theme.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: e.value.map((actor) {
                  final selected = voice.currentActor == actor;
                  return _ActorChip(
                    theme: theme,
                    actor: actor,
                    selected: selected,
                    onTap: () {
                      voice.setActor(actor);
                      voice.playSample();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ActorChip extends StatelessWidget {
  final QThemeData theme;
  final VoiceActor actor;
  final bool selected;
  final VoidCallback onTap;
  const _ActorChip({
    required this.theme,
    required this.actor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = actor.gender == VoiceGender.female
        ? QColors.flameOrangeLight
        : actor.gender == VoiceGender.male
        ? QColors.flameOrange
        : const Color(0xFF8B6914);

    return Material(
      color: selected
          ? accent.withValues(alpha: 0.10)
          : theme.cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accent : theme.textHint.withValues(alpha: 0.25),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [accent, accent.withValues(alpha: 0.6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(
                    actor.name.characters.first,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    actor.name,
                    style: QTextStyles.labelMedium.copyWith(
                      color: selected ? accent : theme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    actor.style,
                    style: QTextStyles.labelSmall.copyWith(
                      color: theme.textHint,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.volume_up,
                size: 14,
                color: selected ? accent : theme.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== 补光色行 ====================

class _LightColorRow extends StatelessWidget {
  final QThemeData theme;
  final CameraState camera;
  const _LightColorRow({required this.theme, required this.camera});

  @override
  Widget build(BuildContext context) {
    final voice = context.read<VoiceState>();
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: LightColor.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (ctx, i) {
          final c = LightColor.values[i];
          final selected = camera.lightColor == c;
          return GestureDetector(
            onTap: () {
              camera.setDefaultLightColor(c);
              voice.playColorVoice(c);
            },
            child: SizedBox(
              width: 48,
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c == LightColor.off
                          ? theme.textHint.withValues(alpha: 0.12)
                          : c.color,
                      border: Border.all(
                        color: selected
                            ? QColors.flameOrange
                            : theme.textHint.withValues(alpha: 0.25),
                        width: selected ? 2.5 : 1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: QColors.flameOrange.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: c == LightColor.off
                        ? Icon(c.icon, size: 16, color: theme.textHint)
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    c.label,
                    style: QTextStyles.labelSmall.copyWith(
                      fontSize: 10,
                      color: selected ? QColors.flameOrange : theme.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== 粒子特效网格 ====================

class _ParticleGrid extends StatelessWidget {
  final QThemeData theme;
  final CameraState camera;
  const _ParticleGrid({required this.theme, required this.camera});

  @override
  Widget build(BuildContext context) {
    final options = <ParticleType?>[null, ...ParticleType.values];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((p) {
        final selected = camera.preferredParticleType == p;
        final label = p?.label ?? '随机';
        final icon = p?.icon ?? Icons.shuffle;
        return GestureDetector(
          onTap: () => camera.setPreferredParticleType(p),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? QColors.flameOrange.withValues(alpha: 0.10)
                  : theme.cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? QColors.flameOrange
                    : theme.textHint.withValues(alpha: 0.25),
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? QColors.flameOrange : theme.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: QTextStyles.labelMedium.copyWith(
                    fontSize: 12,
                    color: selected ? QColors.flameOrange : theme.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ==================== 通用组件 ====================

class _SectionCard extends StatelessWidget {
  final QThemeData theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;
  const _SectionCard({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.18)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1F1A15),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: QColors.flameOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: QColors.flameOrange),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: QTextStyles.titleSmall.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: QTextStyles.labelSmall.copyWith(
                        color: theme.textHint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final QThemeData theme;
  final String label;
  final bool value;
  final String activeText;
  final String inactiveText;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({
    required this.theme,
    required this.label,
    required this.value,
    required this.activeText,
    required this.inactiveText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: QTextStyles.labelLarge.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (value)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: SizedBox(
                        width: 8,
                        height: 8,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          valueColor: AlwaysStoppedAnimation(QColors.flameOrange),
                        ),
                      ),
                    ),
                  Text(
                    value ? activeText : inactiveText,
                    style: QTextStyles.labelSmall.copyWith(
                      color: value ? QColors.flameOrange : theme.textHint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          activeThumbColor: QColors.flameOrange,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _AboutBlock extends StatelessWidget {
  final QThemeData theme;
  const _AboutBlock({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '白雪魔镜不只是相机，而是一面会说话的美颜魔镜。'
          '通过 9 种音色语音互动、9 档补光与 12 种拍照粒子特效，'
          '让每一次自拍都被温柔回应。',
          style: QTextStyles.bodyMedium.copyWith(
            color: theme.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              '版本 1.0.0',
              style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
            ),
            const SizedBox(width: 12),
            Text(
              '清诚家族',
              style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
            ),
          ],
        ),
      ],
    );
  }
}
