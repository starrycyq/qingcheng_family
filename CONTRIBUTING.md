# 贡献指南

欢迎为清诚家族项目贡献代码！本指南将帮助您了解项目的开发流程和规范。

## 🎯 开发流程

### 1. 环境准备

确保您的开发环境满足以下要求：

- Flutter SDK >= 3.24.0
- Dart SDK >= 3.11.3
- Melos (用于Monorepo管理)

### 2. 代码风格

项目使用统一的代码风格规范：

- 遵循 Dart 官方风格指南
- 使用单引号而非双引号
- 要求尾随逗号
- 显式声明返回类型
- 使用 `final` 和 `const` 适当

### 3. 提交规范

提交信息应遵循以下格式：

```
<类型>: <描述>

<详细说明>

<可选的页脚>
```

**类型说明：**
- `feat`: 新功能
- `fix`: 错误修复
- `docs`: 文档更新
- `style`: 代码格式调整
- `refactor`: 代码重构
- `test`: 测试相关
- `chore`: 构建工具或依赖更新

**示例：**
```
feat: 添加用户认证功能

- 实现用户登录/注册界面
- 添加认证状态管理
- 集成本地存储

Closes #123
```

## 🔧 开发规范

### 1. 代码质量

- 所有公共API必须包含文档注释
- 避免使用 `print`，使用日志系统
- 错误处理要完善，避免静默失败
- 遵循单一职责原则

### 2. 测试要求

- 所有公共方法必须有单元测试
- 测试覆盖率应达到80%以上
- 使用有意义的测试名称
- 测试应独立运行，不依赖外部状态

### 3. 包依赖管理

- 优先使用项目内部共享包
- 外部依赖版本要固定
- 避免不必要的依赖
- 定期更新依赖版本

## 📱 应用开发指南

### 1. 创建新应用

1. 在 `apps/` 目录下创建新应用
2. 复制现有应用的 `pubspec.yaml` 模板
3. 在 `melos.yaml` 中添加运行配置
4. 使用共享包进行开发

### 2. 使用设计系统

所有UI组件应使用 `design` 包：

```dart
import 'package:design/design.dart';

// 使用品牌颜色
QColors.flameOrange

// 使用预设组件
QPrimaryButton(
  onPressed: () {},
  child: Text('按钮'),
)
```

### 3. 集成能力系统

应用间通过能力系统进行通信：

```dart
// 注册应用能力
class MyCapability extends CapabilityHandler {
  @override
  String get app => 'myapp';
  
  @override
  CapabilityIdentifier get identifier => 
      CapabilityIdentifier(app: 'myapp', action: 'doSomething');
  
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    // 处理能力调用
    return CapabilityResult.success(result);
  }
}
```

## 🧪 测试指南

### 1. 单元测试

每个包和应用都应包含充分的测试：

```dart
import 'package:flutter_test/flutter_test.dart';

group('MyClass', () {
  late MyClass instance;
  
  setUp(() {
    instance = MyClass();
  });
  
  test('should do something', () {
    expect(instance.doSomething(), equals(expected));
  });
});
```

### 2. 运行测试

```bash
# 运行所有测试
melos run test

# 运行特定包测试
cd packages/design && flutter test
```

## 🔍 代码审查

### 1. 审查要点

- 代码是否符合项目规范
- 是否有充分的测试覆盖
- 是否遵循安全最佳实践
- 性能是否合理
- 文档是否完善

### 2. 审查流程

1. 创建功能分支
2. 实现功能并添加测试
3. 运行所有测试确保通过
4. 提交Pull Request
5. 等待代码审查
6. 根据反馈进行修改
7. 合并到主分支

## 🐛 问题报告

### 1. 报告格式

使用以下模板报告问题：

```markdown
## 问题描述

清晰描述遇到的问题

## 重现步骤

1. 第一步
2. 第二步
3. ...

## 期望行为

描述期望的行为

## 实际行为

描述实际发生的行为

## 环境信息

- 设备: [如: Android 12, iOS 15]
- 应用版本: [如: 1.0.0]
- Flutter版本: [如: 3.24.0]
```

## 📞 联系方式

如有问题或建议，请通过以下方式联系：

- 项目Issues: 报告问题或功能请求
- 讨论区: 技术讨论和方案设计
- 邮件: 重要事项沟通

感谢您的贡献！🎉