import 'package:flutter/material.dart';

/// 六项美颜参数（对齐原版 Android）
class BeautyParams {
  /// 磨皮 0.0-1.0
  final double smoothing;
  /// 美白 0.0-1.0
  final double whitening;
  /// 饱和度 0.0-1.0
  final double saturation;
  /// 色调 -1.0(冷) ~ 1.0(暖)
  final double warmth;
  /// 锐化 0.0-1.0
  final double sharpen;
  /// 对比度 0.0-1.0
  final double contrast;

  const BeautyParams({
    this.smoothing = 0.0,
    this.whitening = 0.0,
    this.saturation = 0.0,
    this.warmth = 0.0,
    this.sharpen = 0.0,
    this.contrast = 0.0,
  });

  static const zero = BeautyParams();

  BeautyParams copyWith({
    double? smoothing,
    double? whitening,
    double? saturation,
    double? warmth,
    double? sharpen,
    double? contrast,
  }) =>
      BeautyParams(
        smoothing: smoothing ?? this.smoothing,
        whitening: whitening ?? this.whitening,
        saturation: saturation ?? this.saturation,
        warmth: warmth ?? this.warmth,
        sharpen: sharpen ?? this.sharpen,
        contrast: contrast ?? this.contrast,
      );

  /// 混合两个参数集
  BeautyParams lerp(BeautyParams other, double t) => BeautyParams(
        smoothing: smoothing + (other.smoothing - smoothing) * t,
        whitening: whitening + (other.whitening - whitening) * t,
        saturation: saturation + (other.saturation - saturation) * t,
        warmth: warmth + (other.warmth - warmth) * t,
        sharpen: sharpen + (other.sharpen - sharpen) * t,
        contrast: contrast + (other.contrast - contrast) * t,
      );

  Map<String, dynamic> toJson() => {
        'smoothing': smoothing,
        'whitening': whitening,
        'saturation': saturation,
        'warmth': warmth,
        'sharpen': sharpen,
        'contrast': contrast,
      };

  factory BeautyParams.fromJson(Map<String, dynamic> json) => BeautyParams(
        smoothing: (json['smoothing'] as num?)?.toDouble() ?? 0.0,
        whitening: (json['whitening'] as num?)?.toDouble() ?? 0.0,
        saturation: (json['saturation'] as num?)?.toDouble() ?? 0.0,
        warmth: (json['warmth'] as num?)?.toDouble() ?? 0.0,
        sharpen: (json['sharpen'] as num?)?.toDouble() ?? 0.0,
        contrast: (json['contrast'] as num?)?.toDouble() ?? 0.0,
      );

  /// 生成 ColorFilter 矩阵（用于实时预览）
  ColorFilter get colorFilter {
    final b = 1.0 + whitening * 0.3; // 美白亮度
    final s = 1.0 - saturation * 0.4; // 饱和系数
    final w = warmth; // 暖色调
    final c = 1.0 + contrast * 0.3; // 对比度
    final mid = 0.5 * (1.0 - c); // 对比度偏移

    // 亮度矩阵
    final br = b;
    final bg = b;
    final bb = b;

    // 饱和度矩阵（基于亮度）
    final sr = (1 - s) * 0.3086 + s;
    final sg = (1 - s) * 0.6094 + s;
    final sb = (1 - s) * 0.0820 + s;
    final sr2 = (1 - s) * 0.3086;
    final sg2 = (1 - s) * 0.6094;
    final sb2 = (1 - s) * 0.0820;

    // 暖色调：红色通道+，蓝色通道-
    final rw = 1.0 + w * 0.15;
    final bw = 1.0 - w * 0.15;

    return ColorFilter.matrix([
      br * sr * rw * c, br * sg2 * rw * c, br * sb2 * rw * c, 0, mid,
      bg * sr2 * c, bg * sg * c, bg * sb2 * c, 0, mid,
      bb * sr2 * bw * c, bb * sg2 * bw * c, bb * sb * bw * c, 0, mid,
      0, 0, 0, 1, 0,
    ]);
  }
}

/// 四种预设美颜风格（对齐原版 Android beauty_styles.yaml）
enum BeautyStyle {
  natural('自然', '自然清透', Icons.auto_awesome, BeautyParams(
    smoothing: 0.95, whitening: 0.55, saturation: 0.15, warmth: 0.1, contrast: 0.1,
  )),
  clear('清透', '清透白皙', Icons.wb_sunny, BeautyParams(
    smoothing: 0.85, whitening: 0.75, saturation: 0.28, sharpen: 0.2, contrast: 0.15,
  )),
  tender('娇嫩', '温柔娇嫩', Icons.favorite, BeautyParams(
    smoothing: 0.95, whitening: 0.6, saturation: 0.22, warmth: 0.55,
  )),
  cool('冷艳', '冷艳白皙', Icons.ac_unit, BeautyParams(
    smoothing: 0.8, whitening: 0.58, saturation: 0.2, warmth: -0.4, sharpen: 0.6, contrast: 0.18,
  ));

  final String label;
  final String description;
  final IconData icon;
  final BeautyParams params;
  const BeautyStyle(this.label, this.description, this.icon, this.params);
}

/// 美颜强度（0-100），统一控制所有参数
class BeautyIntensity {
  final int value;
  const BeautyIntensity(this.value);

  /// 将强度值映射到美颜参数（0=原片，100=满参数）
  double get factor => value / 100.0;

  static const zero = BeautyIntensity(0);
  static const full = BeautyIntensity(100);
}