import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:calendar/main.dart';
import 'package:calendar/state/calendar_state.dart';
import 'package:design/design.dart';

void main() {
  testWidgets('QingChengCalendarApp builds without errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => QThemeProvider(initialTheme: 'zen'),
          ),
          ChangeNotifierProvider(
            create: (_) => CalendarState(),
          ),
        ],
        child: const MaterialApp(
          home: QingChengCalendarApp(),
        ),
      ),
    );

    expect(find.byType(QingChengCalendarApp), findsOneWidget);
  });

  testWidgets('MainScreen displays bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => QThemeProvider(initialTheme: 'zen'),
          ),
          ChangeNotifierProvider(
            create: (_) => CalendarState(),
          ),
        ],
        child: const MaterialApp(
          home: MainScreen(),
        ),
      ),
    );

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('日历'), findsOneWidget);
    expect(find.text('日程'), findsOneWidget);
  });
}
