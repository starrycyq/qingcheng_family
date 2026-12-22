# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Reminder classes
-keep class com.qingcheng.family.reminder.** { *; }

# WorkManager
-keep class androidx.work.** { *; }

# Notification related
-keep class android.app.Notification { *; }
-keep class android.app.Notification$* { *; }
-keep class android.app.NotificationChannel { *; }
-keep class android.app.NotificationManager { *; }

# Alarm related
-keep class android.app.AlarmManager { *; }
-keep class android.app.PendingIntent { *; }

# Vibration
-keep class android.os.Vibrator { *; }

# Audio
-keep class android.media.AudioManager { *; }
-keep class android.media.MediaPlayer { *; }
-keep class android.media.SoundPool { *; }