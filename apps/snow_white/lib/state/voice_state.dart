import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:just_audio/just_audio.dart';
import 'package:storage/storage.dart';
import 'light_color.dart';

/// 语音角色（对齐原版 9 种音色）
enum VoiceActor {
  xiaoyi('female_xiaoyi', '小艺', '活泼闺蜜', VoiceGender.female),
  xiaoxiao('female_xiaoxiao', '晓晓', '知性闺蜜', VoiceGender.female),
  hsiaoyu('female_hsiaoyu', '台湾闺蜜', '温柔闺蜜', VoiceGender.female),
  yunxi('male_yunxi', '云希', '阳光追求者', VoiceGender.male),
  yunjhe('male_yunjhe', '台湾追求者', '温柔追求者', VoiceGender.male),
  yunjian('male_yunjian', '云健', '热情追求者', VoiceGender.male),
  yunxia('male_yunxia', '云夏', '可爱追求者', VoiceGender.male),
  hiugaai('cantonese_hiugaai', '粤语女声A', '粤语闺蜜', VoiceGender.cantonese),
  hiumaan('cantonese_hiumaan', '粤语女声B', '粤语闺蜜', VoiceGender.cantonese);

  final String folder;
  final String name;
  final String style;
  final VoiceGender gender;
  const VoiceActor(this.folder, this.name, this.style, this.gender);
}

enum VoiceGender { female, male, cantonese }

/// 语音管理器（对齐原版 Android 语音系统）
///
/// 升级为 [ChangeNotifier]：UI 可响应正在播放 / 静音 / 当前角色状态，
/// 让"魔镜语音互动"在界面上可见。角色与静音偏好持久化到家族存储。
///
/// 通过 manifest.json 索引全部 872 条语音资源，按角色×类型随机选取，
/// 确保每一条语音都能被触发，不再依赖硬编码文件名拼接。
class VoiceState extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final Random _random = Random();

  /// 语音清单：{角色folder: {类型键: [文件名列表]}}
  Map<String, Map<String, List<String>>> _manifest = {};
  bool _manifestLoaded = false;

  VoiceActor _currentActor = VoiceActor.xiaoyi;
  VoiceActor get currentActor => _currentActor;

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  /// 最近一次播放的文案提示（供 UI 展示"魔镜正在说什么"）
  String _lastCue = '';
  String get lastCue => _lastCue;

  VoiceState() {
    _player.playerStateStream.listen((state) {
      final playing = state.playing;
      if (playing != _isPlaying) {
        _isPlaying = playing;
        notifyListeners();
      }
    });
  }

  /// 初始化：加载语音清单 + 持久化的角色与静音偏好
  Future<void> loadSettings() async {
    await _loadManifest();
    final actorName = QingChengStorage.instance.getFamilyData<String>(
      'snow_white_voice_actor',
    );
    if (actorName != null) {
      try {
        _currentActor = VoiceActor.values.byName(actorName);
      } catch (_) {}
    }
    final muted = QingChengStorage.instance.getFamilyData<String>(
      'snow_white_voice_muted',
    );
    _isMuted = muted == '1';
    notifyListeners();
  }

  Future<void> _loadManifest() async {
    try {
      final str = await rootBundle.loadString('assets/voices/manifest.json');
      final raw = jsonDecode(str) as Map<String, dynamic>;
      _manifest = raw.map((role, types) {
        return MapEntry(
          role,
          (types as Map<String, dynamic>).map(
            (type, files) => MapEntry(type, (files as List).cast<String>()),
          ),
        );
      });
      _manifestLoaded = true;
    } catch (_) {
      _manifestLoaded = false;
    }
  }

  void setActor(VoiceActor actor) {
    if (_currentActor == actor) return;
    _currentActor = actor;
    QingChengStorage.instance.setFamilyData(
      'snow_white_voice_actor',
      actor.name,
    );
    notifyListeners();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      _player.stop();
      _isPlaying = false;
      _lastCue = '';
    }
    QingChengStorage.instance.setFamilyData(
      'snow_white_voice_muted',
      _isMuted ? '1' : '0',
    );
    notifyListeners();
  }

  /// 试听当前角色（设置页用）：播放一句拍照反馈
  void playSample() {
    _lastCue = '试听：${_currentActor.name}';
    playPhotoVoice();
  }

  @override
  Future<void> dispose() async {
    await _player.dispose();
    super.dispose();
  }

  // ===== 核心播放：从 manifest 随机选文件 =====

  /// 从当前角色的 manifest 中按类型键随机选取一条语音播放
  Future<void> _playFromManifest(String typeKey, {String cue = ''}) async {
    if (_isMuted) return;
    if (!_manifestLoaded) return;

    final roleFiles = _manifest[_currentActor.folder];
    if (roleFiles == null) return;
    final files = roleFiles[typeKey];
    if (files == null || files.isEmpty) return;

    final filename = files[_random.nextInt(files.length)];
    await _playVoice(filename, cue: cue);
  }

  /// 从多个候选类型键中随机选一个播放
  Future<void> _playFromTypes(
    List<String> typeKeys, {
    String cue = '',
    Map<String, String>? cues,
  }) async {
    if (_isMuted || !_manifestLoaded) return;
    final roleFiles = _manifest[_currentActor.folder];
    if (roleFiles == null) return;

    // 只保留当前角色实际拥有的类型
    final available = typeKeys.where((k) {
      final f = roleFiles[k];
      return f != null && f.isNotEmpty;
    }).toList();
    if (available.isEmpty) return;

    final picked = available[_random.nextInt(available.length)];
    final finalCue = cues?[picked] ?? cue;
    await _playFromManifest(picked, cue: finalCue);
  }

  Future<void> _playVoice(String filename, {String cue = ''}) async {
    if (_isMuted) return;
    try {
      final path = 'assets/voices/${_currentActor.folder}/$filename';
      await _player.stop();
      await _player.setAsset(path);
      _lastCue = cue;
      notifyListeners();
      await _player.play();
    } catch (_) {
      _isPlaying = false;
      _lastCue = '';
      notifyListeners();
    }
  }

  // ===== 打开App问候 =====
  void playOpenGreeting() {
    if (_isMuted || !_manifestLoaded) return;
    final now = DateTime.now();
    final weekday = _getWeekdayName(now.weekday);
    final period = _getTimePeriod(now.hour);
    final cue = '魔镜向你问好';

    switch (_currentActor.gender) {
      case VoiceGender.female:
        // 女声有完整的 7天×4时段
        _playFromManifest('open_${weekday}_$period', cue: cue);
      case VoiceGender.male:
        // 男声只有 monday / friday / weekend
        if (now.weekday >= 6) {
          _playFromManifest('open_weekend', cue: cue);
        } else if (now.weekday == 5) {
          _playFromManifest('open_friday_$period', cue: cue);
        } else if (now.weekday == 1) {
          _playFromManifest('open_monday_$period', cue: cue);
        }
        // 周二三四男声无问候文件，静默跳过
      case VoiceGender.cantonese:
        if (now.weekday == 5) {
          _playFromManifest('open_friday', cue: cue);
        } else if (now.weekday >= 6) {
          _playFromManifest('open_weekend', cue: cue);
        } else {
          _playFromManifest('open_$period', cue: cue);
        }
    }
  }

  // ===== 补光色切换语音 =====
  void playColorVoice(LightColor color) {
    if (_isMuted || !_manifestLoaded) return;

    // 女声有 blue / gold 额外类型，10% 概率播放作为彩蛋
    if (_currentActor.gender == VoiceGender.female && _random.nextDouble() < 0.1) {
      final extra = _random.nextBool() ? 'color_blue' : 'color_gold';
      final roleFiles = _manifest[_currentActor.folder];
      if (roleFiles != null && roleFiles[extra] != null) {
        _playFromManifest(extra, cue: '魔镜的秘密色卡');
        return;
      }
    }

    String typeKey;
    String cue;
    switch (color) {
      case LightColor.warm:
      case LightColor.warmWhite:
      case LightColor.daylight:
        typeKey = 'color_warm';
        cue = '暖光补光已开启';
      case LightColor.coolWhite:
      case LightColor.iceBlue:
        typeKey = 'color_cool';
        cue = '冷光补光已开启';
      case LightColor.pureWhite:
        typeKey = 'color_natural';
        cue = '自然光补光已开启';
      case LightColor.pink:
        typeKey = 'color_pink';
        cue = '蜜粉补光已开启';
      case LightColor.candle:
        typeKey = 'color_candle';
        cue = '烛光补光已开启';
      default:
        return;
    }
    _playFromManifest(typeKey, cue: cue);
  }

  // ===== 拍照反馈 =====
  void playPhotoVoice() {
    // photo_smile / photo_pose / photo_normal（所有角色）
    // photo_turn / photo_wink（仅女声）
    final types = <String>['photo_smile', 'photo_pose', 'photo_normal'];
    if (_currentActor.gender == VoiceGender.female) {
      types.addAll(['photo_turn', 'photo_wink']);
    }
    _playFromTypes(types, cues: {
      'photo_smile': '笑一个，真美',
      'photo_pose': '这个姿势很好看',
      'photo_normal': '拍得真好看',
      'photo_turn': '转个身，绝了',
      'photo_wink': '眨眼的样子好甜',
    });
  }

  // ===== 随机夸奖 =====
  void playRandomCompliment() {
    // random_beauty / random_style / random_outfit（所有角色）
    // random_eyes / random_hair / random_makeup / random_skin / random_smile（仅女声）
    final types = <String>['random_beauty', 'random_style', 'random_outfit'];
    if (_currentActor.gender == VoiceGender.female) {
      types.addAll(['random_eyes', 'random_hair', 'random_makeup', 'random_skin', 'random_smile']);
    }
    _playFromTypes(types, cues: {
      'random_beauty': '你今天真美',
      'random_style': '这身搭配真好看',
      'random_outfit': '气质真好',
      'random_eyes': '眼睛好有神',
      'random_hair': '发型很适合你',
      'random_makeup': '妆容很精致',
      'random_skin': '皮肤真好',
      'random_smile': '笑容好治愈',
    });
  }

  // ===== 彩蛋（5%概率） =====
  void playEasterEgg() {
    if (_isMuted || !_manifestLoaded) return;
    if (_random.nextDouble() > 0.05) return;
    _playFromTypes(['easter_love', 'easter_funny'], cues: {
      'easter_love': '魔镜的心里话',
      'easter_funny': '魔镜的玩笑',
    });
  }

  // ===== 辅助方法 =====
  String _getWeekdayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'monday';
      case 2:
        return 'tuesday';
      case 3:
        return 'wednesday';
      case 4:
        return 'thursday';
      case 5:
        return 'friday';
      case 6:
        return 'saturday';
      case 7:
        return 'sunday';
      default:
        return 'monday';
    }
  }

  String _getTimePeriod(int hour) {
    if (hour < 6) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    if (hour < 22) return 'evening';
    return 'night';
  }
}
