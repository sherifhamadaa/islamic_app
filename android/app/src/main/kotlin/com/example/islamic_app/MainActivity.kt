package com.example.islamic_app

import android.Manifest
import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "islami/adhan").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "schedule" -> {
                        AdhanScheduler.schedule(this, JSONArray(call.argument<String>("items") ?: "[]"), call.argument<String>("raw") ?: "adhan_1")
                        result.success(true)
                    }
                    "cancel" -> { AdhanScheduler.cancelAll(this); result.success(true) }
                    "test" -> { AdhanScheduler.scheduleTest(this, call.argument<String>("raw") ?: "adhan_1"); result.success(true) }
                    "status" -> {
                        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
                        result.success(mapOf("notif" to nm.areNotificationsEnabled(), "exact" to AdhanScheduler.canExact(this)))
                    }
                    "requestNotif" -> {
                        if (Build.VERSION.SDK_INT >= 33) requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7001)
                        result.success(true)
                    }
                    "requestExact" -> {
                        if (Build.VERSION.SDK_INT >= 31) startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName")))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("adhan", e.message, null)
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "islami/widget").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "update" -> { // حفظ بيانات الودجت وإعادة رسمه
                        IslamiWidgetProvider.save(this, call.argument<String>("hijri") ?: "", call.argument<String>("prayers") ?: "[]",
                            call.argument<Double>("opacity") ?: 0.85, (call.argument<Number>("color") ?: 0xFF0F2E26L).toInt(), call.argument<Boolean>("enabled") ?: true,
                            call.argument<Int>("font") ?: 0, (call.argument<Number>("textColor") ?: 0L).toInt())
                        IslamiWidgetProvider.refresh(this)
                        result.success(true)
                    }
                    "pin" -> { // طلب إضافة الودجت للشاشة الرئيسية
                        val mgr = AppWidgetManager.getInstance(this)
                        val ok = Build.VERSION.SDK_INT >= 26 && mgr.isRequestPinAppWidgetSupported &&
                            mgr.requestPinAppWidget(ComponentName(this, IslamiWidgetProvider::class.java), null, null)
                        result.success(ok)
                    }
                    "count" -> result.success(AppWidgetManager.getInstance(this).getAppWidgetIds(ComponentName(this, IslamiWidgetProvider::class.java)).size)
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("widget", e.message, null)
            }
        }
    }
}
