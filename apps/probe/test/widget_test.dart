// 探针冒烟测试：应用能构建出主页面

import 'package:flutter_test/flutter_test.dart';

import 'package:probe/main.dart';

void main() {
  testWidgets('ProbeApp 构建冒烟测试', (WidgetTester tester) async {
    await tester.pumpWidget(const ProbeApp());
    expect(find.text('清诚探针 · 共享包测试台'), findsOneWidget);
  });
}
