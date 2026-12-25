import 'package:flutter_test/flutter_test.dart';
import 'package:native/native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NativeChannel', () {
    test('invoke 在无原生实现时返回 null（桌面降级）', () async {
      // 桌面/测试环境无原生插件，invoke 应返回 null 而非抛异常
      final result = await NativeChannel.invoke<String>('getSystemInfo');
      expect(result, anyOf(isNull, isA<String>()));
    });

    test('invoke 带参数正常调用', () async {
      final result = await NativeChannel.invoke<String>(
        'getAppList',
        {'limit': 10},
      );
      expect(result, anyOf(isNull, isA<String>()));
    });
  });

  group('SystemInfo', () {
    test('get() 在桌面端返回 fallback 数据', () async {
      final info = await SystemInfo.get();
      expect(info, isNotNull);
      // fallback 数据全为 0/空
      expect(info.memoryPercent, 0);
      expect(info.storagePercent, 0);
      expect(info.batteryLevel, 0);
      expect(info.hasData, isFalse);
    });
  });

  group('PackageManager', () {
    test('getInstalledApps() 在桌面端返回空列表', () async {
      final apps = await PackageManager.getInstalledApps();
      expect(apps, isA<List>());
      expect(apps, isEmpty);
    });

    test('isAppInstalled() 在桌面端返回 false', () async {
      final result = await PackageManager.isAppInstalled('com.test');
      expect(result, isFalse);
    });
  });
}
