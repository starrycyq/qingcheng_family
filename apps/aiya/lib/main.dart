import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'app.dart';
import 'services/service_locator.dart';

/// AIYA - 能力：吐槽
class AiyaRoastCapability extends CapabilityHandler {
  AiyaRoastCapability();
  @override
  String get app => 'aiya';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'aiya',
    action: 'roast',
    description: 'AI吐槽',
  );
  @override
  String get description => 'AI吐槽';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return const CapabilityResult.success({
      'message': 'AIYA 吐槽功能已就绪',
      'available': true,
    });
  }
}

/// AIYA - 能力：科普
class AiyaKnowledgeCapability extends CapabilityHandler {
  AiyaKnowledgeCapability();
  @override
  String get app => 'aiya';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'aiya',
    action: 'knowledge',
    description: 'AI科普',
  );
  @override
  String get description => 'AI科普';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return const CapabilityResult.success({
      'message': 'AIYA 科普功能已就绪',
      'available': true,
    });
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.aiya');

  // 注册能力
  CapabilityRegistry.instance.register(AiyaRoastCapability());
  CapabilityRegistry.instance.register(AiyaKnowledgeCapability());

  // 注册 IPC 发现
  try {
    final discovery = IpcDiscovery(appId: 'aiya', packageName: 'com.qingcheng.aiya');
    await discovery.register(
      const FamilyAppInfo(
        appId: 'aiya',
        packageName: 'com.qingcheng.aiya',
        version: '1.0.0',
        displayName: '哎呀吐槽',
        capabilities: [
          AppCapability(method: 'roast', description: 'AI吐槽'),
          AppCapability(method: 'knowledge', description: 'AI科普'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[aiya] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

  // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'aiya', packageName: 'com.qingcheng.aiya');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  // 初始化 AI 服务
  await ServiceLocator().init();

  runApp(const AIYAApp());
}
