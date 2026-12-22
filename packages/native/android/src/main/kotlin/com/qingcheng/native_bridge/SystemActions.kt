package com.qingcheng.native_bridge

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings

class SystemActions(private val context: Context) {

    fun openSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openAppDetails(packageName: String): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            intent.data = Uri.parse("package:$packageName")
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openWifiSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_WIFI_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openBluetoothSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openDisplaySettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_DISPLAY_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openDevelopmentSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openAccessibilitySettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    @Suppress("DEPRECATION")
    fun openNotificationSettings(packageName: String? = null): Boolean {
        return try {
            val intent = if (packageName != null) {
                Intent("android.settings.APP_NOTIFICATION_SETTINGS").apply {
                    putExtra("app_package", packageName)
                    putExtra("android.provider.extra.APP_PACKAGE", packageName)
                }
            } else {
                Intent("android.settings.NOTIFICATION_SETTINGS")
            }
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openStorageSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_INTERNAL_STORAGE_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openBatterySettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openAppPermissions(packageName: String): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            intent.data = Uri.parse("package:$packageName")
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openInstallUnknownApps(): Boolean {
        return try {
            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES)
            } else {
                Intent(Settings.ACTION_SECURITY_SETTINGS)
            }
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openDeepLink(uri: String): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uri))
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    fun openSettingAction(action: String): Boolean {
        return try {
            val settingsAction: String = when (action) {
                "ACTION_SETTINGS" -> Settings.ACTION_SETTINGS
                "ACTION_APPLICATION_SETTINGS" -> Settings.ACTION_APPLICATION_SETTINGS
                "ACTION_APPLICATION_DETAILS_SETTINGS" -> Settings.ACTION_APPLICATION_DETAILS_SETTINGS
                "ACTION_APPLICATION_DEVELOPMENT_SETTINGS" -> Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS
                "ACTION_WIFI_SETTINGS" -> Settings.ACTION_WIFI_SETTINGS
                "ACTION_BLUETOOTH_SETTINGS" -> Settings.ACTION_BLUETOOTH_SETTINGS
                "ACTION_DISPLAY_SETTINGS" -> Settings.ACTION_DISPLAY_SETTINGS
                "ACTION_ACCESSIBILITY_SETTINGS" -> Settings.ACTION_ACCESSIBILITY_SETTINGS
                "ACTION_NOTIFICATION_SETTINGS" -> "android.settings.NOTIFICATION_SETTINGS"
                "ACTION_NOTIFICATION_LISTENER_SETTINGS" -> "android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS"
                "ACTION_USAGE_ACCESS_SETTINGS" -> Settings.ACTION_USAGE_ACCESS_SETTINGS
                "ACTION_MANAGE_OVERLAY_PERMISSION" -> Settings.ACTION_MANAGE_OVERLAY_PERMISSION
                "ACTION_MANAGE_WRITE_SETTINGS" -> Settings.ACTION_MANAGE_WRITE_SETTINGS
                "ACTION_MEMORY_CARD_SETTINGS" -> Settings.ACTION_MEMORY_CARD_SETTINGS
                "ACTION_INTERNAL_STORAGE_SETTINGS" -> Settings.ACTION_INTERNAL_STORAGE_SETTINGS
                "ACTION_BATTERY_SAVER_SETTINGS" -> Settings.ACTION_BATTERY_SAVER_SETTINGS
                "ACTION_SECURITY_SETTINGS" -> Settings.ACTION_SECURITY_SETTINGS
                "ACTION_PRIVACY_SETTINGS" -> Settings.ACTION_PRIVACY_SETTINGS
                "ACTION_LOCATION_SOURCE_SETTINGS" -> Settings.ACTION_LOCATION_SOURCE_SETTINGS
                "ACTION_DATE_SETTINGS" -> Settings.ACTION_DATE_SETTINGS
                "ACTION_SOUND_SETTINGS" -> Settings.ACTION_SOUND_SETTINGS
                "ACTION_ADD_ACCOUNT" -> Settings.ACTION_ADD_ACCOUNT
                "ACTION_SYNC_SETTINGS" -> Settings.ACTION_SYNC_SETTINGS
                "ACTION_NETWORK_OPERATOR_SETTINGS" -> Settings.ACTION_NETWORK_OPERATOR_SETTINGS
                "ACTION_DATA_ROAMING_SETTINGS" -> Settings.ACTION_DATA_ROAMING_SETTINGS
                "ACTION_INPUT_METHOD_SETTINGS" -> Settings.ACTION_INPUT_METHOD_SETTINGS
                "ACTION_PRINT_SETTINGS" -> Settings.ACTION_PRINT_SETTINGS
                "ACTION_NFC_SETTINGS" -> Settings.ACTION_NFC_SETTINGS
                else -> action
            }
            val intent = Intent(settingsAction)
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }
}
