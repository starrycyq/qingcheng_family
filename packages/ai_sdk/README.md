# 清诚AI SDK

清诚家族生态的AI能力SDK，提供统一的多提供商AI服务接口。

## 🎯 功能特性

- **多提供商支持**: OpenAI、DeepSeek、DashScope
- **流式响应**: 支持实时流式对话
- **会话管理**: 完整的会话历史管理
- **执行闭环**: 智能执行和结果处理
- **统一接口**: 一致的API设计

## 📦 安装

在 `pubspec.yaml` 中添加依赖：

```yaml
dependencies:
  qingcheng_ai_sdk:
    path: ../qingcheng_ai_sdk
```

## 🚀 快速开始

### 基础使用

```dart
import 'package:qingcheng_ai_sdk/qingcheng_ai_sdk.dart';

void main() async {
  // 创建AI实例
  final ai = QingChengAI();
  
  // 同步对话
  final result = await ai.chat(
    AiConfig(
      provider: AiProviderType.deepseek,
      model: 'deepseek-chat',
      temperature: 0.7,
    ),
    [
      AiMessage.user('你好，请介绍一下清诚家族'),
    ],
  );
  
  print(result.content);
}
```

### 流式对话

```dart
final stream = ai.chatStream(config, messages);

await for (final chunk in stream) {
  if (chunk.isContent) {
    print(chunk.content);
  }
}
```

## 📚 API 参考

### QingChengAI

主入口类，管理所有AI提供商和会话。

#### 属性

- `chatManager` - 会话管理器实例

#### 方法

- `getProvider(AiProviderType)` - 获取指定提供商
- `registerProvider(AiProviderType, AiProvider)` - 注册自定义提供商
- `chat(AiConfig, List<AiMessage>)` - 同步对话
- `chatStream(AiConfig, List<AiMessage>)` - 流式对话
- `generateSessionId()` - 生成会话ID

### AiProvider

AI提供商抽象基类。

#### 实现类

- `OpenAiProvider` - OpenAI提供商
- `DeepSeekProvider` - DeepSeek提供商  
- `DashScopeProvider` - 阿里云DashScope提供商

### ChatManager

会话管理器，提供会话历史管理功能。

#### 方法

- `createSession(String)` - 创建新会话
- `getSession(String)` - 获取会话
- `addMessage(String, AiMessage)` - 添加消息
- `getMessages(String)` - 获取会话消息
- `clearSession(String)` - 清空会话

### AiConfig

AI调用配置。

#### 属性

- `provider` - 提供商类型
- `model` - 模型名称
- `temperature` - 温度参数
- `maxTokens` - 最大token数
- `stream` - 是否流式

### AiMessage

AI消息模型。

#### 工厂方法

- `AiMessage.user(String)` - 用户消息
- `AiMessage.assistant(String)` - 助手消息
- `AiMessage.system(String)` - 系统消息

## 🔧 高级用法

### 自定义提供商

```dart
class MyCustomProvider extends AiProvider {
  @override
  String get name => 'MyProvider';
  
  @override
  Future<AiResult> chat(AiConfig config, List<AiMessage> messages) {
    // 实现自定义逻辑
  }
}

// 注册自定义提供商
ai.registerProvider(AiProviderType.custom, MyCustomProvider());
```

### 执行闭环

```dart
final loop = ExecutionLoop(
  ai: ai,
  config: config,
  initialPrompt: '请帮我分析这个任务',
);

final result = await loop.execute();
```

## 🧪 测试

运行测试：

```bash
cd packages/qingcheng_ai_sdk
flutter test
```

## 📄 许可证

MIT License