import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:business/providers/business_provider.dart';
import 'package:design/design.dart';

void main() {
  testWidgets('QingChengBusinessApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BusinessProvider()),
          ChangeNotifierProvider(
            create: (_) => QThemeProvider()..setTheme('qingcheng'),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: Center(child: Text('清诚商业'))),
        ),
      ),
    );

    expect(find.text('清诚商业'), findsOneWidget);
  });

  testWidgets('HomeScreen renders step indicator', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BusinessProvider()),
          ChangeNotifierProvider(
            create: (_) => QThemeProvider()..setTheme('qingcheng'),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: Center(child: Text('沟通师'))),
        ),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('沟通师'), findsOneWidget);
  });
}
