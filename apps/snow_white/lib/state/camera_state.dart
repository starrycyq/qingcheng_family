import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:storage/storage.dart';
import 'beauty_params.dart';
import 'light_color.dart';
import '../widgets/particle_painter.dart';

/// 照片数据
class PhotoItem {
  final String id;
  final String path;
  final BeautyParams beautyParams;
  final BeautyStyle? style;
  final int intensity;
  final DateTime takenAt;
  final bool isFavorite;

  const PhotoItem({
    required this.id,
    required this.path,
    required this.beautyParams,
    this.style,
    this.intensity = 50,
    required this.takenAt,
    this.isFavorite = false,
  });

  String get filterLabel => style?.label ?? '自定义';

  PhotoItem copyWith({
    BeautyParams? beautyParams,
    BeautyStyle? style,
    int? intensity,
    bool? isFavorite,
  }) => PhotoItem(
    id: id,
    path: path,
    beautyParams: beautyParams ?? this.beautyParams,
    style: style ?? this.style,
    intensity: intensity ?? this.intensity,
    takenAt: takenAt,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  factory PhotoItem.fromJson(Map<String, dynamic> json) => PhotoItem(
    id: json['id'] as String,
    path: json['path'] as String,
    beautyParams: json['beautyParams'] != null
        ? BeautyParams.fromJson(json['beautyParams'] as Map<String, dynamic>)
        : BeautyParams.zero,
    style: json['style'] != null
        ? BeautyStyle.values.byName(json['style'] as String)
        : null,
    intensity: json['intensity'] as int? ?? 50,
    takenAt: DateTime.parse(json['takenAt'] as String),
    isFavorite: json['isFavorite'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'path': path,
    'beautyParams': beautyParams.toJson(),
    'style': style?.name,
    'intensity': intensity,
    'takenAt': takenAt.toIso8601String(),
    'isFavorite': isFavorite,
  };
}

enum AspectRatio {
  ratio1_1('1:1', 1.0),
  ratio4_3('4:3', 4 / 3),
  ratio16_9('16:9', 16 / 9),
  ratio9_16('9:16', 9 / 16),
  ratio3_2('3:2', 3 / 2);

  final String label;
  final double ratio;
  const AspectRatio(this.label, this.ratio);
}

enum PhotoSortMode {
  newest('最新', Icons.access_time),
  oldest('最早', Icons.history),
  byFilter('风格', Icons.auto_awesome);

  final String label;
  final IconData icon;
  const PhotoSortMode(this.label, this.icon);
}

class CameraState extends ChangeNotifier {
  // ===== 相机控制器 =====
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _hasCamera = false;

  CameraController? get controller => _controller;
  bool get isCameraInitialized => _isCameraInitialized;
  bool get hasCamera => _hasCamera;

  // ===== 美颜系统（对齐原版） =====
  BeautyStyle? _currentStyle;
  BeautyStyle? get currentStyle => _currentStyle;

  BeautyParams _beautyParams = BeautyParams.zero;
  BeautyParams get beautyParams => _beautyParams;

  int _beautyIntensity = 50;
  int get beautyIntensity => _beautyIntensity;

  /// 当前生效的美颜参数（强度缩放后）
  BeautyParams get effectiveBeautyParams {
    if (_currentStyle != null) {
      return _currentStyle!.params.lerp(
        BeautyParams.zero,
        1.0 - _beautyIntensity / 100.0,
      );
    }
    return _beautyParams.lerp(
      BeautyParams.zero,
      1.0 - _beautyIntensity / 100.0,
    );
  }

  ColorFilter get currentColorFilter => effectiveBeautyParams.colorFilter;

  // ===== 补光系统（对齐原版） =====
  LightColor _lightColor = LightColor.off;
  LightColor get lightColor => _lightColor;

  double _lightIntensity = 0.8;
  double get lightIntensity => _lightIntensity;

  // ===== 相机设置 =====
  bool _isFrontCamera = true;
  bool get isFrontCamera => _isFrontCamera;

  bool _gridEnabled = false;
  bool get gridEnabled => _gridEnabled;

  bool _isTimerMode = false;
  bool get isTimerMode => _isTimerMode;

  int _timerSeconds = 3;
  int get timerSeconds => _timerSeconds;

  AspectRatio _aspectRatio = AspectRatio.ratio16_9;
  AspectRatio get aspectRatio => _aspectRatio;

  // 相机区域高度比例（双指缩放调整，控制中间相机区占比）
  double _cameraFlex = 5.0;
  double get cameraFlex => _cameraFlex;

  // ===== 粒子动画 =====
  final ParticleSystem _particleSystem = ParticleSystem();
  ParticleSystem get particleSystem => _particleSystem;

  // ===== 偏好设置（持久化，供设置页配置） =====
  ParticleType? _preferredParticleType; // null = 随机
  ParticleType? get preferredParticleType => _preferredParticleType;

  // ===== 视频录制 =====
  bool _isRecordingVideo = false;
  bool get isRecordingVideo => _isRecordingVideo;

  // ===== 照片管理 =====
  List<PhotoItem> _photos = [];
  List<PhotoItem> get photos => List.unmodifiable(_photos);

  List<PhotoItem> get favoritePhotos =>
      _photos.where((p) => p.isFavorite).toList();

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  PhotoSortMode _sortMode = PhotoSortMode.newest;
  PhotoSortMode get sortMode => _sortMode;

  final Set<String> _selectedIds = {};
  Set<String> get selectedIds => Set.unmodifiable(_selectedIds);
  bool get isBatchMode => _selectedIds.isNotEmpty;

  List<PhotoItem> get filteredPhotos {
    var result = List<PhotoItem>.from(_photos);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where(
            (p) =>
                p.filterLabel.toLowerCase().contains(q) ||
                '${p.takenAt.month}/${p.takenAt.day}'.contains(q),
          )
          .toList();
    }
    switch (_sortMode) {
      case PhotoSortMode.newest:
        result.sort((a, b) => b.takenAt.compareTo(a.takenAt));
      case PhotoSortMode.oldest:
        result.sort((a, b) => a.takenAt.compareTo(b.takenAt));
      case PhotoSortMode.byFilter:
        result.sort((a, b) => a.filterLabel.compareTo(b.filterLabel));
    }
    return result;
  }

  int get totalPhotos => _photos.length;
  int get totalFavorites => favoritePhotos.length;

  // ===== 初始化 =====
  Future<void> init() async {
    await _loadSettings();
    await _loadPhotos();
    await _initCamera();
  }

  Future<void> _loadSettings() async {
    final pref = QingChengStorage.instance.getFamilyData<String>(
      'snow_white_particle_pref',
    );
    if (pref != null && pref != 'random') {
      try {
        _preferredParticleType = ParticleType.values.byName(pref);
      } catch (_) {}
    }
    final defaultLight = QingChengStorage.instance.getFamilyData<String>(
      'snow_white_default_light',
    );
    if (defaultLight != null) {
      try {
        _lightColor = LightColor.values.byName(defaultLight);
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _loadPhotos() async {
    final data = QingChengStorage.instance.getFamilyData<String>(
      'snow_white_photos',
    );
    if (data != null) {
      final list = jsonDecode(data) as List;
      _photos = list
          .map((e) => PhotoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        _hasCamera = true;
        await _startCamera();
      }
    } catch (_) {
      _hasCamera = false;
    }
    notifyListeners();
  }

  Future<void> _startCamera() async {
    if (_cameras.isEmpty) return;
    try {
      await _controller?.dispose();
      final cameraDesc = _isFrontCamera
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first,
            )
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first,
            );
      _controller = CameraController(
        cameraDesc,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _controller!.initialize();
      _isCameraInitialized = true;
      notifyListeners();
    } catch (_) {
      _isCameraInitialized = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // ===== 持久化 =====
  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      'snow_white_photos',
      jsonEncode(_photos.map((e) => e.toJson()).toList()),
    );
  }

  // ===== 美颜操作 =====
  void setStyle(BeautyStyle style) {
    _currentStyle = style;
    _beautyParams = style.params;
    notifyListeners();
  }

  void setBeautyParam(BeautyParams params) {
    _currentStyle = null;
    _beautyParams = params;
    notifyListeners();
  }

  void setBeautyIntensity(int intensity) {
    _beautyIntensity = intensity.clamp(0, 100);
    notifyListeners();
  }

  void setBeautySmoothing(double v) {
    _currentStyle = null;
    _beautyParams = _beautyParams.copyWith(smoothing: v.clamp(0.0, 1.0));
    notifyListeners();
  }

  void setBeautyWhitening(double v) {
    _currentStyle = null;
    _beautyParams = _beautyParams.copyWith(whitening: v.clamp(0.0, 1.0));
    notifyListeners();
  }

  // ===== 补光操作 =====
  void setLightColor(LightColor color) {
    _lightColor = color;
    notifyListeners();
  }

  /// 设置默认补光色（持久化，下次启动仍生效）
  void setDefaultLightColor(LightColor color) {
    _lightColor = color;
    QingChengStorage.instance.setFamilyData(
      'snow_white_default_light',
      color.name,
    );
    notifyListeners();
  }

  /// 设置偏好粒子特效（null = 随机）
  void setPreferredParticleType(ParticleType? type) {
    _preferredParticleType = type;
    QingChengStorage.instance.setFamilyData(
      'snow_white_particle_pref',
      type?.name ?? 'random',
    );
    notifyListeners();
  }

  void setLightIntensity(double intensity) {
    _lightIntensity = intensity.clamp(0.0, 1.0);
    notifyListeners();
  }

  // ===== 相机操作 =====
  void setAspectRatio(AspectRatio ratio) {
    _aspectRatio = ratio;
    notifyListeners();
  }

  /// 设置相机区域高度比例（双指缩放，范围 3-12）
  void setCameraFlex(double flex) {
    _cameraFlex = flex.clamp(3.0, 12.0);
    notifyListeners();
  }

  Future<void> toggleCamera() async {
    _isFrontCamera = !_isFrontCamera;
    if (_hasCamera) {
      await _startCamera();
    } else {
      notifyListeners();
    }
  }

  void toggleGrid() {
    _gridEnabled = !_gridEnabled;
    notifyListeners();
  }

  void toggleTimer() {
    _isTimerMode = !_isTimerMode;
    notifyListeners();
  }

  void setTimerSeconds(int seconds) {
    _timerSeconds = seconds;
    notifyListeners();
  }

  // ===== 粒子动画 =====
  void emitParticles(
    ParticleType type, {
    required double x,
    required double y,
  }) {
    _particleSystem.emit(type, x: x, y: y);
    notifyListeners();
  }

  void updateParticles(double dt) {
    _particleSystem.update(dt);
  }

  // ===== 视频录制 =====
  Future<bool> startVideoRecording() async {
    if (!_hasCamera ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return false;
    }
    try {
      await _controller!.startVideoRecording();
      _isRecordingVideo = true;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> stopVideoRecording() async {
    if (!_isRecordingVideo) return null;
    try {
      final xFile = await _controller!.stopVideoRecording();
      final dir = await getApplicationDocumentsDirectory();
      final videoDir = Directory('${dir.path}/snow_white_videos');
      if (!await videoDir.exists()) {
        await videoDir.create(recursive: true);
      }
      final videoId = DateTime.now().millisecondsSinceEpoch.toString();
      final videoPath = '${videoDir.path}/$videoId.mp4';
      await File(xFile.path).rename(videoPath);
      _isRecordingVideo = false;
      notifyListeners();
      return videoPath;
    } catch (_) {
      _isRecordingVideo = false;
      notifyListeners();
      return null;
    }
  }

  // ===== 拍照 =====
  Future<PhotoItem?> takePhoto() async {
    // 有真实相机时拍照
    if (_hasCamera && _controller != null && _controller!.value.isInitialized) {
      try {
        final xFile = await _controller!.takePicture();
        final bytes = await xFile.readAsBytes();
        final processedBytes = await _applyBeautyToImage(bytes);
        final dir = await getApplicationDocumentsDirectory();
        final photoDir = Directory('${dir.path}/snow_white_photos');
        if (!await photoDir.exists()) {
          await photoDir.create(recursive: true);
        }
        final photoId = DateTime.now().millisecondsSinceEpoch.toString();
        final photoPath = '${photoDir.path}/$photoId.jpg';
        await File(photoPath).writeAsBytes(processedBytes);
        final photo = PhotoItem(
          id: photoId,
          path: photoPath,
          beautyParams: effectiveBeautyParams,
          style: _currentStyle,
          intensity: _beautyIntensity,
          takenAt: DateTime.now(),
        );
        _photos.insert(0, photo);
        await _save();
        notifyListeners();
        return photo;
      } catch (_) {
        // 失败回退到模拟
      }
    }

    // 模拟模式
    final photo = PhotoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      path: '/tmp/photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
      beautyParams: effectiveBeautyParams,
      style: _currentStyle,
      intensity: _beautyIntensity,
      takenAt: DateTime.now(),
    );
    _photos.insert(0, photo);
    await _save();
    notifyListeners();
    return photo;
  }

  /// 使用 image 库应用美颜效果
  Future<Uint8List> _applyBeautyToImage(Uint8List bytes) async {
    try {
      var image = img.decodeImage(bytes);
      if (image == null) return bytes;

      final p = effectiveBeautyParams;

      // 美白：亮度提升
      if (p.whitening > 0) {
        image = img.adjustColor(image, brightness: 1.0 + p.whitening * 0.35);
      }

      // 饱和度
      if (p.saturation > 0) {
        image = img.adjustColor(image, saturation: 1.0 + p.saturation * 0.3);
      }

      // 色调
      if (p.warmth.abs() > 0.01) {
        image = img.adjustColor(image, hue: p.warmth * 30);
      }

      // 对比度
      if (p.contrast > 0) {
        image = img.adjustColor(image, contrast: 1.0 + p.contrast * 0.3);
      }

      // 磨皮：高斯模糊（简化版）
      if (p.smoothing > 0) {
        image = img.gaussianBlur(image, radius: (p.smoothing * 3).toInt());
      }

      // 锐化
      if (p.sharpen > 0) {
        image = img.convolution(image, filter: [0, -1, 0, -1, 5, -1, 0, -1, 0]);
      }

      return Uint8List.fromList(img.encodeJpg(image));
    } catch (_) {
      return bytes;
    }
  }

  // ===== 照片管理操作 =====
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortMode(PhotoSortMode mode) {
    _sortMode = mode;
    notifyListeners();
  }

  void toggleSelectPhoto(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    notifyListeners();
  }

  void batchFavorite() {
    for (final id in _selectedIds.toList()) {
      final idx = _photos.indexWhere((p) => p.id == id);
      if (idx >= 0) {
        _photos[idx] = _photos[idx].copyWith(
          isFavorite: !_photos[idx].isFavorite,
        );
      }
    }
    _selectedIds.clear();
    _save();
    notifyListeners();
  }

  void batchDelete() {
    final ids = _selectedIds.toList();
    for (final id in ids) {
      final idx = _photos.indexWhere((p) => p.id == id);
      if (idx >= 0) {
        try {
          File(_photos[idx].path).delete();
        } catch (_) {}
        _photos.removeAt(idx);
      }
    }
    _selectedIds.clear();
    _save();
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final idx = _photos.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      _photos[idx] = _photos[idx].copyWith(
        isFavorite: !_photos[idx].isFavorite,
      );
      _save();
      notifyListeners();
    }
  }

  void deletePhoto(String id) {
    final idx = _photos.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      try {
        File(_photos[idx].path).delete();
      } catch (_) {}
      _photos.removeAt(idx);
      _save();
      notifyListeners();
    }
  }

  void changePhotoIntensity(String id, int intensity) {
    final idx = _photos.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      _photos[idx] = _photos[idx].copyWith(intensity: intensity);
      _save();
      notifyListeners();
    }
  }

  void changePhotoStyle(String id, BeautyStyle style) {
    final idx = _photos.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      _photos[idx] = _photos[idx].copyWith(
        style: style,
        beautyParams: style.params,
      );
      _save();
      notifyListeners();
    }
  }
}
