package com.layatanahi.store

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "com.layatanahi.app/notifications"
    private val navigationChannelName = "com.layatanahi.app/navigation"
    private var profileMediaHandler: ProfileMediaChannelHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize Android notification channel for Android 8.0+
        createNotificationChannels()
        CrossAppSsoChannelHandler.register(this, flutterEngine)
        PasskeyBiometricChannelHandler.register(this, flutterEngine)
        profileMediaHandler = ProfileMediaChannelHandler(this).also {
            it.register(flutterEngine)
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, navigationChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "moveToBackground" -> {
                    val moved = moveTaskToBack(true)
                    result.success(moved)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "openSystemNotificationSettings" -> {
                    try {
                        val intent = Intent().apply {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                action = Settings.ACTION_APP_NOTIFICATION_SETTINGS
                                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                            } else {
                                action = "android.settings.APP_NOTIFICATION_SETTINGS"
                                putExtra("app_package", packageName)
                                putExtra("app_uid", applicationInfo.uid)
                            }
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("INTENT_ERROR", e.localizedMessage, null)
                    }
                }
                "areSystemNotificationsEnabled" -> {
                    try {
                        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        val isEnabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            notificationManager.areNotificationsEnabled()
                        } else {
                            true
                        }
                        result.success(isEnabled)
                    } catch (e: Exception) {
                        result.success(true)
                    }
                }
                "playNotificationSound" -> {
                    try {
                        val notificationUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                        val ringtone = RingtoneManager.getRingtone(applicationContext, notificationUri)
                        ringtone?.play()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SOUND_ERROR", e.localizedMessage, null)
                    }
                }
                "triggerVibration" -> {
                    val pattern = call.argument<String>("pattern") ?: "standard"
                    try {
                        triggerHapticVibration(pattern)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("VIBRATION_ERROR", e.localizedMessage, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    @Suppress("DEPRECATION")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
    ) {
        if (profileMediaHandler?.onRequestPermissionsResult(
                requestCode,
                permissions,
                grantResults,
            ) == true
        ) {
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (profileMediaHandler?.onActivityResult(requestCode, resultCode, data) == true) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val defaultSoundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

            val customerChannel = NotificationChannel(
                "layatanahi_customer_general",
                "Layatanahi Notifications",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Customer orders, deliveries, payments, support, and account notifications"
                setSound(defaultSoundUri, audioAttributes)
                enableVibration(true)
                enableLights(true)
            }
            manager.createNotificationChannel(customerChannel)

            val alertsChannel = NotificationChannel(
                "layatanahi_alerts",
                "Layatanahi Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Order updates, deals, messages, and security notices"
                setSound(defaultSoundUri, audioAttributes)
                enableVibration(true)
                enableLights(true)
            }
            manager.createNotificationChannel(alertsChannel)
        }
    }

    private fun triggerHapticVibration(pattern: String) {
        val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

        when (pattern) {
            "short_pulse" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    vibrator.vibrate(VibrationEffect.createOneShot(100, VibrationEffect.DEFAULT_AMPLITUDE))
                } else {
                    @Suppress("DEPRECATION")
                    vibrator.vibrate(100)
                }
            }
            "double_pulse" -> {
                val timings = longArrayOf(0, 100, 80, 120)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    vibrator.vibrate(VibrationEffect.createWaveform(timings, -1))
                } else {
                    @Suppress("DEPRECATION")
                    vibrator.vibrate(timings, -1)
                }
            }
            "heartbeat" -> {
                val timings = longArrayOf(0, 80, 90, 140, 100, 80, 90, 140)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    vibrator.vibrate(VibrationEffect.createWaveform(timings, -1))
                } else {
                    @Suppress("DEPRECATION")
                    vibrator.vibrate(timings, -1)
                }
            }
            else -> {
                val timings = longArrayOf(0, 180, 100, 180)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    vibrator.vibrate(VibrationEffect.createWaveform(timings, -1))
                } else {
                    @Suppress("DEPRECATION")
                    vibrator.vibrate(timings, -1)
                }
            }
        }
    }
}
