# AIYA - 哎呀吐槽

一个用轻松吐槽的方式做AI科普，对技术祛魅的Flutter应用。

## 项目结构

```
lib/
├── config/          # 配置文件
│   ├── api_config.dart      # API配置
│   ├── app_config.dart      # 应用配置
│   └── theme_config.dart    # 主题配置
├── models/          # 数据模型
│   ├── message.dart         # 消息模型
│   └── ai_response.dart     # AI响应模型
├── prompts/         # 提示词模板
│   ├── core_prompt.dart     # 核心提示词
│   ├── roast_templates.dart # 吐槽模板
│   └── knowledge_articles.dart # 知识文章
├── screens/         # 页面
│   ├── chat/                # 对话页面
│   ├── home/                # 首页
│   ├── knowledge/           # 知识页面
│   ├── news/                # 热点吐槽页面
│   └── settings/            # 设置页面
├── services/        # 服务层
│   ├── ai/                  # AI服务
│   ├── storage/             # 存储服务
│   └── service_locator.dart # 服务定位器
├── widgets/         # 组件（待扩展）
├── utils/           # 工具类（待扩展）
├── app.dart         # 应用入口
└── main.dart        # 主函数
```

## 主要功能

1. **AI吐槽工具**
   - 黑话翻译官
   - 阴阳怪气翻译
   - 废话文学
   - 借口生成器
   - 毒鸡汤
   - 万能吐槽
   - 朋友圈文案
   - 领导话术翻译
   - 相亲吐槽
   - 砍价话术
   - 热点吐槽

2. **AI科普**
   - 基础概念讲解
   - 技术祛魅文章

3. **AIYA时刻**
   - 吐槽后的治愈总结

## 技术特点

- **安全存储**: 使用flutter_secure_storage安全存储API密钥
- **多主题支持**: 支持15种预设主题颜色
- **多AI提供商**: 支持阿里、字节、DeepSeek、智谱、Kimi等
- **统一状态管理**: 使用Provider进行状态管理
- **服务定位器**: 简单的依赖注入

## 代码质量改进

### 已修复的问题

1. ✅ **重复类定义** - 统一Message和AIResponse模型
2. ✅ **缺失文件导入** - 创建news_screen.dart
3. ✅ **拼写错误** - 修复¥n→\n
4. ✅ **安全存储** - 使用flutter_secure_storage存储API密钥
5. ✅ **异步状态管理** - 添加mounted检查
6. ✅ **空列表访问** - 使用firstOrNull
7. ✅ **错误处理** - 提取通用错误处理方法
8. ✅ **暗色模式** - 移除，添加多主题支持
9. ✅ **数据模型** - 创建统一的models目录
10. ✅ **服务定位器** - 添加ServiceLocator

### 最佳实践

- 所有异步操作都检查mounted状态
- API密钥使用安全存储
- 统一的错误处理机制
- 清晰的代码注释
- 模块化的项目结构

## 运行方式

```bash
flutter pub get
flutter run
```

## 配置说明

1. 在设置页面选择AI提供商
2. 输入对应的API Key
3. 选择想要的吐槽强度
4. 开始使用各种吐槽功能

## 依赖说明

- `provider`: 状态管理
- `dio`: HTTP请求
- `shared_preferences`: 普通配置存储
- `flutter_secure_storage`: 安全存储API密钥
- `flutter_markdown`: Markdown渲染
- `flutter_animate`: 动画效果
- `google_fonts`: 字体支持
- `uuid`: UUID生成
- `intl`: 国际化支持
