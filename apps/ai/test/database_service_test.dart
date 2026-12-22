import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ai/database/database_service.dart';
import 'package:ai_sdk/ai_sdk.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseService', () {
    late DatabaseService db;

    setUp(() async {
      db = DatabaseService.instance;
      await db.initialize();
    });

    tearDown(() async {
      await db.dispose();
    });

    test('should create and retrieve session', () async {
      const config = AiConfig(
        provider: AiProviderType.dashscope,
        apiKey: 'test',
        model: 'qwen-turbo',
        baseUrl: '',
      );

      final session = await db.createSession(
        config: config,
        title: 'Test Session',
      );
      expect(session['title'], 'Test Session');
      expect(session['id'], isNotNull);

      final sessions = await db.getSessions();
      expect(sessions.length, greaterThanOrEqualTo(1));
    });

    test('should save and load messages', () async {
      const config = AiConfig(
        provider: AiProviderType.dashscope,
        apiKey: 'test',
        model: 'qwen-turbo',
        baseUrl: '',
      );

      final session = await db.createSession(config: config);
      final sessionId = session['id'] as String;

      final message = AiMessage(
        role: AiRole.user,
        content: 'Hello',
        timestamp: DateTime.now(),
      );

      await db.saveMessage(sessionId, message);
      final messages = await db.loadMessages(sessionId);
      expect(messages.length, 1);
      expect(messages.first.content, 'Hello');
    });

    test('should save and load AI config', () async {
      const config = AiConfig(
        provider: AiProviderType.deepseek,
        apiKey: 'sk-test',
        model: 'deepseek-chat',
        baseUrl: 'https://api.deepseek.com',
      );

      await db.saveAiConfig(config);
      final loaded = await db.loadActiveConfig();
      expect(loaded, isNotNull);
      expect(loaded!.model, 'deepseek-chat');
    });
  });
}
