package com.qingcheng.ipc

import android.content.ContentProvider
import android.content.ContentUris
import android.content.ContentValues
import android.content.UriMatcher
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.net.Uri
import android.util.Log

/// IPC ContentProvider —— 用 SQLite 存储跨 app 的 IPC 消息数据。
///
/// Uri 格式：content://{authority}/ipc/{key}
/// - query：读 key 对应的 JSON value
/// - insert：写 key-value
/// - delete：删 key
///
/// 所有家族 app 声明同一个 ContentProvider 类（authority 各自不同），
/// 同 UID app 通过 ContentResolver 跨进程读写。
class IpcContentProvider : ContentProvider() {

    companion object {
        private const val TAG = "IpcContentProvider"
        private const val PATH_IPC = "ipc"
        private const val CODE_IPC = 1

        private const val DB_NAME = "qingcheng_ipc.db"
        private const val DB_VERSION = 1
        private const val TABLE = "ipc_data"
    }

    private val uriMatcher = UriMatcher(UriMatcher.NO_MATCH).apply {
        addURI("*", "$PATH_IPC/*", CODE_IPC)
    }

    private var dbHelper: SQLiteOpenHelper? = null

    private class IpcDbHelper(ctx: android.content.Context) :
        SQLiteOpenHelper(ctx, DB_NAME, null, DB_VERSION) {

        override fun onCreate(db: SQLiteDatabase) {
            db.execSQL(
                "CREATE TABLE $TABLE (" +
                "key TEXT PRIMARY KEY," +
                "value TEXT NOT NULL" +
                ")"
            )
        }

        override fun onOpen(db: SQLiteDatabase) {
            super.onOpen(db)
            // 注意：不要在这里执行 PRAGMA journal_mode=TRUNCATE——实测会破坏
            // Android SQLiteDatabase 的连接状态，导致后续 query 全部报
            // "Queries can be performed using SQLiteDatabase query or rawQuery"。
            // Android 9+ 的兼容性 WAL 已按单连接/进程管理，跨进程可见性靠调用方
            // 重试机制（ipc_message_queue._invoke）兜底。
        }

        override fun onUpgrade(db: SQLiteDatabase, oldV: Int, newV: Int) {
            db.execSQL("DROP TABLE IF EXISTS $TABLE")
            onCreate(db)
        }
    }

    override fun onCreate(): Boolean {
        dbHelper = IpcDbHelper(requireNotNull(context))
        Log.i(TAG, "ContentProvider onCreate")
        return true
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? {
        val key = uri.lastPathSegment ?: return null
        val db = dbHelper?.readableDatabase ?: return null
        return db.query(
            TABLE,
            projection ?: arrayOf("key", "value"),
            "key = ?",
            arrayOf(key),
            null,
            null,
            sortOrder,
        )
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? {
        val key = uri.lastPathSegment ?: return null
        val value = values?.getAsString("value") ?: return null
        val db = dbHelper?.writableDatabase ?: return null
        val cv = ContentValues().apply {
            put("key", key)
            put("value", value)
        }
        db.insertWithOnConflict(TABLE, null, cv, SQLiteDatabase.CONFLICT_REPLACE)
        Log.i(TAG, "insert key=$key")
        return ContentUris.withAppendedId(uri, 0)
    }

    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ): Int {
        val key = uri.lastPathSegment ?: return 0
        val db = dbHelper?.writableDatabase ?: return 0
        val value = values?.getAsString("value") ?: return 0
        val cv = ContentValues().apply { put("value", value) }
        return db.update(TABLE, cv, "key = ?", arrayOf(key))
    }

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int {
        val key = uri.lastPathSegment ?: return 0
        val db = dbHelper?.writableDatabase ?: return 0
        return db.delete(TABLE, "key = ?", arrayOf(key))
    }

    override fun getType(uri: Uri): String? = "vnd.android.cursor.item/vnd.qingcheng.ipc"
}
