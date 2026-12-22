# Brain 配置文件（ai_config.json）

brain（AI 大脑）的 AI 配置从固定用户文件读取，**不在 UI 手填**。由 agent 在构建 app 时生成这份配置，随 app 一起交付到用户手机，用户开箱即用。日后改接口/模型/Key 只需改这份文档。

## 文件位置

app documents 目录下的 `ai_config.json`：

```
<app documents>/ai_config.json
```

## JSON 格式

```json
{
  "provider": "deepseek",
  "apiKey": "sk-xxxxxxxxxxxx",
  "model": "deepseek-chat",
  "baseUrl": "https://api.deepseek.com/v1/chat/completions",
  "temperature": 0.7,
  "maxTokens": 4096,
  "systemPrompt": "你是一个友好、专业的AI助手。"
}
```

| 字段 | 类型 | 必填 | 说明 |
|---|---|---|---|
| `provider` | String | 是 | AI 厂商，见下方可选值 |
| `apiKey` | String | 是 | 该厂商的 API Key |
| `model` | String | 是 | 模型名，如 `deepseek-chat` |
| `baseUrl` | String | 是 | 厂商的 chat completions 端点 |
| `temperature` | double | 否 | 默认 0.7 |
| `maxTokens` | int | 否 | 默认 4096 |
| `systemPrompt` | String | 否 | 系统提示词 |

## provider 可选值

| 值 | 厂商 | baseUrl 示例 |
|---|---|---|
| `dashscope` | 通义千问 | `https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions` |
| `deepseek` | DeepSeek | `https://api.deepseek.com/v1/chat/completions` |
| `openai` | OpenAI | `https://api.openai.com/v1/chat/completions` |
| `zhipu` | 智谱清言 | `https://open.bigmodel.cn/api/paas/v4/chat/completions` |
| `moonshot` | 月之暗面 | `https://api.moonshot.cn/v1/chat/completions` |
| `baichuan` | 百川智能 | `https://api.baichuan-ai.com/v1/chat/completions` |
| `xunfei` | 讯飞星火 | `https://spark-api-open.xf-yun.com/v1/chat/completions` |
| `hunyuan` | 腾讯混元 | `https://api.hunyuan.cloud.tencent.com/v1/chat/completions` |

## agent 生成规范

构建 brain app 时，agent 应：

1. 询问用户（或从用户既有配置）拿到 provider / apiKey / model
2. 生成 `ai_config.json`，放入 app documents 目录（构建后随 app 交付）
3. 配置文件**不进 git**（含 apiKey，是用户私有配置）

## 读取逻辑

brain 启动时（`brain_state.initialize()`）：
1. 读 `ai_config.json`，读到则用
2. 文件不存在 → 设置页显示"配置未设置"提示，不静默失败

配置**不再存数据库**（`ai_configs` 表已废弃）。数据库只保留对话历史（`chat_sessions` / `chat_messages`）。旧数据库有 `ai_configs` 表的，迁移时自动删除死列。

## 代码位置

- 读取/写入：`apps/ai/lib/config/brain_config_file.dart`
- 加载入口：`apps/ai/lib/state/brain_state.dart` 的 `initialize()`

> AI生成
