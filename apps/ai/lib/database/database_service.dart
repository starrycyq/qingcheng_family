import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:ai_sdk/ai_sdk.dart';
import 'package:uuid/uuid.dart';

/// AI应用数据库服务
///
/// 使用 sqflite 实现对话会话与消息持久化（配置改为文件读取，不在 DB）
class DatabaseService {
  DatabaseService._();
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();

  Database? _db;
  Database get db => _db!;

  Future<void> initialize() async {
    _db = await _initDb();
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, 'qingcheng_ai.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE chat_sessions (
            id TEXT PRIMARY KEY,
            title TEXT,
            provider TEXT,
            model TEXT,
            system_prompt TEXT,
            created_at TEXT,
            updated_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE chat_messages (
            id TEXT PRIMARY KEY,
            session_id TEXT,
            role TEXT,
            content TEXT,
            timestamp TEXT,
            is_streaming INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // v1→v2：配置改为文件读取，chat_sessions 去掉 api_key/base_url/temperature/max_tokens 死列
        if (oldVersion < 2) {
          await _dropConfigColumns(db);
        }
      },
    );
  }

  /// 删除 chat_sessions 表里配置相关的死列（配置已改为文件读取）
  Future<void> _dropConfigColumns(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(chat_sessions)');
    final names = cols.map((c) => c['name'] as String).toSet();
    const dead = ['api_key', 'base_url', 'temperature', 'max_tokens'];
    for (final col in dead) {
      if (names.contains(col)) {
        try {
          await db.execute('ALTER TABLE chat_sessions DROP COLUMN $col');
        } catch (_) {
          // SQLite < 3.35 不支持 DROP COLUMN，回退重建表
          await db.execute('''
            CREATE TABLE chat_sessions_new (
              id TEXT PRIMARY KEY,
              title TEXT,
              provider TEXT,
              model TEXT,
              system_prompt TEXT,
              created_at TEXT,
              updated_at TEXT
            )
          ''');
          await db.execute(
            'INSERT INTO chat_sessions_new (id, title, provider, model, system_prompt, created_at, updated_at) '
            'SELECT id, title, provider, model, system_prompt, created_at, updated_at FROM chat_sessions',
          );
          await db.execute('DROP TABLE chat_sessions');
          await db.execute('ALTER TABLE chat_sessions_new RENAME TO chat_sessions');
          break;
        }
      }
    }
  }

  // ==================== 会话管理 ====================

  Future<Map<String, dynamic>> createSession({
    required AiConfig config,
    String title = '新对话',
    String? systemPrompt,
  }) async {
    final id = const Uuid().v4();
    final now = DateTime.now().toIso8601String();

    // 只存展示需要的字段（provider/model），不存 api_key/base_url 等敏感配置（配置走文件）
    await db.insert('chat_sessions', {
      'id': id,
      'title': title,
      'provider': config.provider.name,
      'model': config.model,
      'system_prompt': systemPrompt,
      'created_at': now,
      'updated_at': now,
    });

    return {'id': id, 'title': title};
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    return await db.query('chat_sessions', orderBy: 'updated_at DESC');
  }

  Future<void> deleteSession(String id) async {
    await db.delete('chat_messages', where: 'session_id = ?', whereArgs: [id]);
    await db.delete('chat_sessions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateSessionTitle(String id, String title) async {
    await db.update(
      'chat_sessions',
      {'title': title},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== 消息管理 ====================

  Future<void> saveMessage(String sessionId, AiMessage message) async {
    await db.insert('chat_messages', {
      'id': '${sessionId}_${message.timestamp.millisecondsSinceEpoch}',
      'session_id': sessionId,
      'role': message.role.name,
      'content': message.content,
      'timestamp': message.timestamp.toIso8601String(),
      'is_streaming': message.isStreaming ? 1 : 0,
    });

    await db.update(
      'chat_sessions',
      {'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  Future<List<AiMessage>> loadMessages(String sessionId) async {
    final rows = await db.query(
      'chat_messages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp ASC',
    );

    return rows
        .map(
          (r) => AiMessage(
            role: AiRole.values.byName(r['role'] as String),
            content: r['content'] as String,
            timestamp: DateTime.parse(r['timestamp'] as String),
            isStreaming: (r['is_streaming'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<void> dispose() async {
    await _db?.close();
  }
}
