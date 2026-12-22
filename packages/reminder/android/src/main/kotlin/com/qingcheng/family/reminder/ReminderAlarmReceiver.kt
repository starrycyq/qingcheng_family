package com.qingcheng.family.reminder

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * 提醒闹钟广播接收器
 *
 * 用于接收定时提醒并触发通知
 */
class ReminderAlarmReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "ReminderAlarmReceiver"
        const val EXTRA_REMINDER_ID = "reminder_id"
        const val EXTRA_REMINDER_TYPE = "reminder_type"
        const val EXTRA_REMINDER_TITLE = "reminder_title"
        const val EXTRA_REMINDER_MESSAGE = "reminder_message"
    }

    override fun onReceive(context: Context, intent: Intent) {
        Log.d(TAG, "收到提醒闹钟广播")
        
        val reminderId = intent.getStringExtra(EXTRA_REMINDER_ID)
        val reminderType = intent.getStringExtra(EXTRA_REMINDER_TYPE)
        val reminderTitle = intent.getStringExtra(EXTRA_REMINDER_TITLE)
        val reminderMessage = intent.getStringExtra(EXTRA_REMINDER_MESSAGE)

        Log.d(TAG, "提醒ID: $reminderId, 类型: $reminderType")
        Log.d(TAG, "标题: $reminderTitle, 消息: $reminderMessage")

        // TODO: 实现通知显示逻辑
    }
}