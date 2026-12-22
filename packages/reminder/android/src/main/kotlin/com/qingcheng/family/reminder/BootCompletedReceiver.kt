package com.qingcheng.family.reminder

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * 开机启动广播接收器
 *
 * 用于在设备重启后恢复提醒任务
 */
class BootCompletedReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "BootCompletedReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            Log.d(TAG, "设备启动完成，开始恢复提醒任务")
            // TODO: 实现提醒任务恢复逻辑
        }
    }
}