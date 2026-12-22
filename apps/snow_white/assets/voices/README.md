# 白雪公主镜灯 - 语音包集成文档

## 概述

本语音包为"白雪公主的镜灯"App提供智能语音匹配系统，根据用户使用场景自动播放合适的夸奖语音。

**统计数据**
- 总文件数: **1036 个 MP3**
- 音色数量: **9 种**
- 独立文案: **293 条**
- 支持场景: 打开App / 选色卡 / 拍照 / 随机夸奖 / 彩蛋

---

## 目录结构

```
voice_pack_final/
├── voice_mapping.json          # 语音映射配置文件 (JSON)
├── README.md                   # 本文档
│
├── female/                     # 女声 (闺蜜视角)
│   ├── female_xiaoyi/          # 小艺 - 活泼闺蜜 (174个)
│   ├── female_xiaoxiao/        # 晓晓 - 知性闺蜜 (174个)
│   └── female_hsiaoyu/         # 台湾闺蜜 (174个)
│
├── male/                       # 男声 (追求者视角)
│   ├── male_yunxi/             # 云希 - 阳光追求者 (56个)
│   ├── male_yunjhe/            # 台湾追求者 (56个)
│   ├── male_yunjian/           # 云健 - 热情追求者 (56个)
│   └── male_yunxia/            # 云夏 - 可爱追求者 (56个)
│
└── cantonese/                  # 粤语
    ├── cantonese_hiugaai/      # 粤语女声A (63个)
    └── cantonese_hiumaan/      # 粤语女声B (63个)
```

---

## 音色列表

### 女声 (闺蜜视角)

| 音色ID | 名称 | Edge-TTS ID | 风格 | 文件数 |
|--------|------|-------------|------|--------|
| xiaoyi | 小艺 | zh-CN-XiaoyiNeural | 活泼闺蜜 | 174 |
| xiaoxiao | 晓晓 | zh-CN-XiaoxiaoNeural | 知性闺蜜 | 174 |
| hsiaoyu | 台湾闺蜜 | zh-TW-HsiaoYuNeural | 温柔闺蜜 | 174 |

### 男声 (追求者视角)

| 音色ID | 名称 | Edge-TTS ID | 风格 | 文件数 |
|--------|------|-------------|------|--------|
| yunxi | 云希 | zh-CN-YunxiNeural | 阳光追求者 | 56 |
| yunjhe | 台湾追求者 | zh-TW-YunJheNeural | 温柔追求者 | 56 |
| yunjian | 云健 | zh-CN-YunjianNeural | 热情追求者 | 56 |
| yunxia | 云夏 | zh-CN-YunxiaNeural | 可爱追求者 | 56 |

### 粤语

| 音色ID | 名称 | Edge-TTS ID | 风格 | 文件数 |
|--------|------|-------------|------|--------|
| hiugaai | 粤语女声A | zh-HK-HiuGaaiNeural | 粤语闺蜜 | 63 |
| hiumaan | 粤语女声B | zh-HK-HiuMaanNeural | 粤语闺蜜 | 63 |

---

## 触发场景

### 1. 打开App (open)

根据**星期几 + 时间段**播放对应语音。

#### 女声 (按星期+时段)

```
文件命名格式: open_{星期}_{时段}_{序号}.mp3

星期: monday, tuesday, wednesday, thursday, friday, saturday, sunday
时段: morning, afternoon, evening, night
```

| 场景 | 文件示例 | 文案示例 |
|------|---------|---------|
| 周一早晨 | open_monday_morning_001.mp3 | "姐妹，周一也要元气满满哦！" |
| 周五晚上 | open_friday_evening_017.mp3 | "周五晚上！今晚你最闪耀！" |
| 周末早晨 | open_saturday_morning_026.mp3 | "周六早安，睡到自然醒的感觉真好！" |

#### 男声 (简化版)

```
文件命名格式: open_{星期}_{时段}_{序号}.mp3
或: open_weekend_{序号}.mp3
```

| 场景 | 文件示例 | 文案示例 |
|------|---------|---------|
| 周一早晨 | open_monday_morning_001.mp3 | "早安！今天也很有精神呢" |
| 周五晚上 | open_friday_evening_006.mp3 | "周五晚上，有安排吗？" |
| 周末 | open_weekend_009.mp3 | "周末早安" |

#### 粤语 (按时段)

```
文件命名格式: open_{时段}_{序号}.mp3
或: open_friday_{序号}.mp3, open_weekend_{序号}.mp3
```

| 场景 | 文件示例 | 文案示例 |
|------|---------|---------|
| 早晨 | open_morning_001.mp3 | "早晨！今日又咁靓！" |
| 周五 | open_friday_013.mp3 | "周五啦！心情好唔好？" |

---

### 2. 选择色卡 (color)

根据**色卡类型**播放对应语音。

```
文件命名格式: color_{类型}_{序号}.mp3

类型: warm(暖光), cool(冷光), natural(自然光), pink(粉光), candle(烛光), gold(金光), blue(蓝光)
```

| 色卡类型 | 女声数 | 男声数 | 粤语数 | 文案示例 |
|---------|--------|--------|--------|---------|
| warm (暖光) | 8 | 3 | 4 | "暖光下的你太有氛围了！" |
| cool (冷光) | 8 | 3 | 4 | "冷光高级感拉满！" |
| natural (自然光) | 8 | 3 | 4 | "自然光下也这么美！" |
| pink (粉光) | 5 | - | 2 | "粉粉嫩嫩的好可爱！" |
| candle (烛光) | 5 | - | 2 | "烛光氛围感绝了！" |
| gold (金光) | 3 | - | - | "金色好显贵气！" |
| blue (蓝光) | 3 | - | - | "蓝色好清新！" |

---

### 3. 拍照 (photo)

根据**拍照动作**播放对应语音。

```
文件命名格式: photo_{动作}_{序号}.mp3

动作: smile(微笑), pose(摆姿势), normal(普通), wink(眨眼), turn(回头)
```

| 动作类型 | 女声数 | 男声数 | 粤语数 | 文案示例 |
|---------|--------|--------|--------|---------|
| smile (微笑) | 8 | 3 | 3 | "这笑容甜到我心里了！" |
| pose (摆姿势) | 8 | 3 | 2 | "这个姿势绝了！" |
| normal (普通) | 8 | 3 | 3 | "这张必须收藏！" |
| wink (眨眼) | 3 | - | - | "这个wink好俏皮！" |
| turn (回头) | 3 | - | - | "转头那一下好美！" |

---

### 4. 随机夸奖 (random)

**随机触发**，提供各类夸奖。

```
文件命名格式: random_{类型}_{序号}.mp3

类型: beauty(美貌), style(气质), outfit(穿搭), hair(发型), makeup(妆容), skin(皮肤), eyes(眼睛), smile(笑容)
```

| 夸奖类型 | 女声数 | 男声数 | 粤语数 | 文案示例 |
|---------|--------|--------|--------|---------|
| beauty (美貌) | 17 | 10 | 8 | "今天又美出新高度！" |
| style (气质) | 9 | 5 | 3 | "气质这一块拿捏了！" |
| outfit (穿搭) | 8 | 5 | 3 | "这穿搭太有品味了！" |
| hair (发型) | 5 | - | - | "发型换了吗？更美了！" |
| makeup (妆容) | 6 | - | - | "今天的妆容绝了！" |
| skin (皮肤) | 4 | - | - | "皮肤好好啊！" |
| eyes (眼睛) | 3 | - | - | "眼睛好有神！" |
| smile (笑容) | 3 | - | - | "笑起来好甜！" |

---

### 5. 彩蛋 (easter)

**低概率触发**，提供特别惊喜。

```
文件命名格式: easter_{类型}_{序号}.mp3

类型: love(深情), funny(搞笑)
```

| 彩蛋类型 | 女声数 | 男声数 | 粤语数 | 文案示例 |
|---------|--------|--------|--------|---------|
| love (深情) | 4 | 5 | 4 | "你是我见过最美的风景" |
| funny (搞笑) | 4 | 2 | 3 | "再照镜子就要被自己美晕啦！" |

---

## 集成示例

### Python 示例

```python
import json
import random
import os
from datetime import datetime

class VoicePlayer:
    def __init__(self, voice_pack_path):
        self.voice_pack_path = voice_pack_path
        with open(os.path.join(voice_pack_path, "voice_mapping.json"), "r", encoding="utf-8") as f:
            self.mapping = json.load(f)
    
    def get_open_voice(self, gender="female"):
        """获取打开App时的语音文件"""
        now = datetime.now()
        weekday = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"][now.weekday()]
        hour = now.hour
        
        # 判断时间段
        if 6 <= hour < 12:
            period = "morning"
        elif 12 <= hour < 18:
            period = "afternoon"
        elif 18 <= hour < 22:
            period = "evening"
        else:
            period = "night"
        
        # 构建文件前缀
        if gender == "female":
            prefix = f"open_{weekday}_{period}"
            voice_folder = random.choice(list(self.mapping["voices"]["female"].keys()))
        elif gender == "male":
            if weekday in ["saturday", "sunday"]:
                prefix = "open_weekend"
            else:
                prefix = f"open_{weekday}_{period}"
            voice_folder = random.choice(list(self.mapping["voices"]["male"].keys()))
        else:  # cantonese
            prefix = f"open_{period}"
            voice_folder = random.choice(list(self.mapping["voices"]["cantonese"].keys()))
        
        # 获取匹配的文件列表
        voice_info = self.mapping["voices"][gender][voice_folder]
        folder_path = os.path.join(self.voice_pack_path, gender, voice_info["folder"])
        
        files = [f for f in os.listdir(folder_path) if f.startswith(prefix)]
        if files:
            return os.path.join(folder_path, random.choice(files))
        return None
    
    def get_color_voice(self, color_type, gender="female"):
        """获取选择色卡时的语音文件"""
        prefix = f"color_{color_type}"
        
        if gender == "female":
            voice_folder = random.choice(list(self.mapping["voices"]["female"].keys()))
        elif gender == "male":
            voice_folder = random.choice(list(self.mapping["voices"]["male"].keys()))
        else:
            voice_folder = random.choice(list(self.mapping["voices"]["cantonese"].keys()))
        
        voice_info = self.mapping["voices"][gender][voice_folder]
        folder_path = os.path.join(self.voice_pack_path, gender, voice_info["folder"])
        
        files = [f for f in os.listdir(folder_path) if f.startswith(prefix)]
        if files:
            return os.path.join(folder_path, random.choice(files))
        return None
    
    def get_photo_voice(self, action, gender="female"):
        """获取拍照时的语音文件"""
        prefix = f"photo_{action}"
        
        if gender == "female":
            voice_folder = random.choice(list(self.mapping["voices"]["female"].keys()))
        elif gender == "male":
            voice_folder = random.choice(list(self.mapping["voices"]["male"].keys()))
        else:
            voice_folder = random.choice(list(self.mapping["voices"]["cantonese"].keys()))
        
        voice_info = self.mapping["voices"][gender][voice_folder]
        folder_path = os.path.join(self.voice_pack_path, gender, voice_info["folder"])
        
        files = [f for f in os.listdir(folder_path) if f.startswith(prefix)]
        if files:
            return os.path.join(folder_path, random.choice(files))
        return None
    
    def get_random_voice(self, gender="female", category=None):
        """获取随机夸奖语音"""
        if category is None:
            category = random.choice(["beauty", "style", "outfit", "hair", "makeup", "skin", "eyes", "smile"])
        
        prefix = f"random_{category}"
        
        if gender == "female":
            voice_folder = random.choice(list(self.mapping["voices"]["female"].keys()))
        elif gender == "male":
            voice_folder = random.choice(list(self.mapping["voices"]["male"].keys()))
        else:
            voice_folder = random.choice(list(self.mapping["voices"]["cantonese"].keys()))
        
        voice_info = self.mapping["voices"][gender][voice_folder]
        folder_path = os.path.join(self.voice_pack_path, gender, voice_info["folder"])
        
        files = [f for f in os.listdir(folder_path) if f.startswith(prefix)]
        if files:
            return os.path.join(folder_path, random.choice(files))
        
        # 如果该类型没有文件，回退到 beauty
        prefix = "random_beauty"
        files = [f for f in os.listdir(folder_path) if f.startswith(prefix)]
        if files:
            return os.path.join(folder_path, random.choice(files))
        return None

# 使用示例
if __name__ == "__main__":
    player = VoicePlayer("E:/models/projects/01-music-video-generator/output/voice_pack_final")
    
    # 打开App
    voice = player.get_open_voice("female")
    print(f"打开App语音: {voice}")
    
    # 选择暖光色卡
    voice = player.get_color_voice("warm", "female")
    print(f"暖光色卡语音: {voice}")
    
    # 拍照微笑
    voice = player.get_photo_voice("smile", "female")
    print(f"拍照微笑语音: {voice}")
    
    # 随机夸奖
    voice = player.get_random_voice("female")
    print(f"随机夸奖语音: {voice}")
```

### JavaScript 示例

```javascript
class VoicePlayer {
  constructor(voicePackPath) {
    this.voicePackPath = voicePackPath;
    this.mapping = require('./voice_mapping.json');
  }

  getWeekday() {
    const days = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    return days[new Date().getDay()];
  }

  getTimePeriod() {
    const hour = new Date().getHours();
    if (hour >= 6 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 18) return 'afternoon';
    if (hour >= 18 && hour < 22) return 'evening';
    return 'night';
  }

  getRandomVoice(gender) {
    const voices = Object.keys(this.mapping.voices[gender]);
    return voices[Math.floor(Math.random() * voices.length)];
  }

  getOpenVoice(gender = 'female') {
    const weekday = this.getWeekday();
    const period = this.getTimePeriod();
    
    let prefix;
    const voiceFolder = this.getRandomVoice(gender);
    
    if (gender === 'female') {
      prefix = `open_${weekday}_${period}`;
    } else if (gender === 'male') {
      prefix = (weekday === 'saturday' || weekday === 'sunday') 
        ? 'open_weekend' 
        : `open_${weekday}_${period}`;
    } else {
      prefix = `open_${period}`;
    }
    
    const voiceInfo = this.mapping.voices[gender][voiceFolder];
    return `${this.voicePackPath}/${gender}/${voiceInfo.folder}/${prefix}_001.mp3`;
  }

  getColorVoice(colorType, gender = 'female') {
    const voiceFolder = this.getRandomVoice(gender);
    const voiceInfo = this.mapping.voices[gender][voiceFolder];
    return `${this.voicePackPath}/${gender}/${voiceInfo.folder}/color_${colorType}_001.mp3`;
  }

  getPhotoVoice(action, gender = 'female') {
    const voiceFolder = this.getRandomVoice(gender);
    const voiceInfo = this.mapping.voices[gender][voiceFolder];
    return `${this.voicePackPath}/${gender}/${voiceInfo.folder}/photo_${action}_001.mp3`;
  }
}

// 使用示例
const player = new VoicePlayer('./voice_pack_final');
console.log('打开App语音:', player.getOpenVoice('female'));
console.log('暖光色卡语音:', player.getColorVoice('warm', 'female'));
console.log('拍照微笑语音:', player.getPhotoVoice('smile', 'female'));
```

---

## 智能语音匹配建议

### 推荐策略

1. **打开App时**：优先使用女声，按星期+时段匹配
2. **选色卡时**：根据色卡类型播放对应语音
3. **拍照时**：根据用户动作（微笑/pose/普通等）匹配
4. **随机时刻**：从随机夸奖池中抽取，类型可随机或按用户偏好
5. **彩蛋**：设置低概率（如5%）触发，增加惊喜感

### 音色切换策略

1. **按天切换**：每天随机选择一个女声音色，保持新鲜感
2. **按时段切换**：早晨用活泼音色，晚上用温柔音色
3. **按心情切换**：提供用户手动切换音色的选项
4. **地域匹配**：台湾用户优先使用台湾音色，粤语用户使用粤语音色

---

## 注意事项

1. **文件命名**：所有文件使用 `小写字母_下划线` 格式
2. **编码**：文案使用 UTF-8 编码
3. **播放间隔**：建议同类型语音播放间隔不少于 30 秒，避免重复
4. **彩蛋概率**：建议设置为 5% 左右的低概率触发
5. **男声使用**：男声文案偏少，建议在特定场景（如周五晚上、周末）使用

---

## 更新日志

- **2026-04-05**: 初始版本，1036个语音文件
  - 女声 522 个 (3音色 × 174文案)
  - 男声 224 个 (4音色 × 56文案)
  - 粤语 126 个 (2音色 × 63文案)

---

## 联系方式

如有问题，请联系开发团队。
