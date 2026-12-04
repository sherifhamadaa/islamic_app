package com.example.islamic_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// ودجت الشاشة الرئيسية: التاريخ الهجري والصلاة القادمة بعد تنازلي حي
class IslamiWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, build(context)) // نحدّث كل نسخة من الودجت
        schedule(context) // نجدول التحديث التالي
    }

    // عند حذف آخر نسخة من الشاشة الرئيسية نوقف التفعيل ليتبعه مفتاح التطبيق
    override fun onDisabled(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("enabled", false).apply()
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).edit().putBoolean("flutter.islami_widget_on", false).apply()
    }

    companion object {
        const val PREFS = "islami_widget" // ملف إعدادات الودجت
        private val LAYOUTS = intArrayOf(R.layout.widget_islami, R.layout.widget_islami_f1, R.layout.widget_islami_f2, R.layout.widget_islami_f3, R.layout.widget_islami_f4, R.layout.widget_islami_f5, R.layout.widget_islami_f6) // تصميم لكل خط

        // يعيد رسم كل نسخ الودجت (يُستدعى بعد وصول بيانات جديدة من التطبيق)
        fun refresh(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, IslamiWidgetProvider::class.java))
            if (ids.isEmpty()) return
            for (id in ids) mgr.updateAppWidget(id, build(context))
            schedule(context)
        }

        // يحفظ البيانات القادمة من فلاتر
        fun save(context: Context, hijri: String, prayers: String, opacity: Double, color: Int, enabled: Boolean, font: Int, textColor: Int) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString("hijri", hijri).putString("prayers", prayers)
                .putFloat("opacity", opacity.toFloat()).putInt("color", color).putBoolean("enabled", enabled).putInt("font", font).putInt("textColor", textColor).apply()
        }

        private fun nextPrayer(arr: JSONArray, now: Long): Pair<String, Long>? {
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                val t = o.getLong("t")
                if (t > now) return Pair(o.getString("n"), t)
            }
            return null
        }

        fun build(context: Context): RemoteViews {
            val sp = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val rv = RemoteViews(context.packageName, LAYOUTS[sp.getInt("font", 0).coerceIn(0, LAYOUTS.size - 1)])
            val color = sp.getInt("color", 0xFF0F2E26.toInt())
            val opacity = sp.getFloat("opacity", 0.85f)
            // لون الخلفية وشفافيتها
            rv.setInt(R.id.w_bg, "setColorFilter", color)
            rv.setInt(R.id.w_bg, "setImageAlpha", (opacity.coerceIn(0.1f, 1f) * 255).toInt())
            // لون الكتابة حسب سطوع الخلفية
            val lum = (0.299 * Color.red(color) + 0.587 * Color.green(color) + 0.114 * Color.blue(color)) / 255
            val dark = lum < 0.55 || opacity < 0.35 && lum < 0.8
            val custom = sp.getInt("textColor", 0) // 0 = تلقائي حسب الخلفية
            val main = if (custom != 0) custom else if (dark) Color.WHITE else Color.parseColor("#14201C")
            val soft = if (custom != 0) (custom and 0x00FFFFFF) or (0xCC shl 24) else if (dark) Color.parseColor("#E6C77A") else Color.parseColor("#7A5A1A")
            for (id in intArrayOf(R.id.w_name, R.id.w_time, R.id.w_count)) rv.setTextColor(id, main)
            for (id in intArrayOf(R.id.w_hijri, R.id.w_left)) rv.setTextColor(id, soft)
            // التاريخ الهجري
            rv.setTextViewText(R.id.w_hijri, sp.getString("hijri", "") ?: "")
            // الصلاة القادمة
            val now = System.currentTimeMillis()
            val next = try { nextPrayer(JSONArray(sp.getString("prayers", "[]")), now) } catch (e: Exception) { null }
            if (!sp.getBoolean("enabled", true)) { // أوقفه المستخدم من التطبيق
                rv.setTextViewText(R.id.w_name, "الودجت متوقف")
                rv.setTextViewText(R.id.w_time, "")
                rv.setTextViewText(R.id.w_hijri, "للإزالة: اضغط مطولًا ثم احذف")
                rv.setViewVisibility(R.id.w_left, View.GONE)
                rv.setViewVisibility(R.id.w_count, View.GONE)
            } else if (next == null) {
                rv.setTextViewText(R.id.w_name, "إسلامي")
                rv.setTextViewText(R.id.w_time, "")
                rv.setTextViewText(R.id.w_hijri, "افتح التطبيق لتحديث المواقيت")
                rv.setViewVisibility(R.id.w_left, View.GONE)
                rv.setViewVisibility(R.id.w_count, View.GONE)
            } else {
                rv.setTextViewText(R.id.w_name, "صلاة " + next.first)
                rv.setTextViewText(R.id.w_time, SimpleDateFormat("h:mm a", Locale("ar")).format(Date(next.second)))
                rv.setViewVisibility(R.id.w_left, View.VISIBLE)
                rv.setViewVisibility(R.id.w_count, View.VISIBLE)
                rv.setChronometerCountDown(R.id.w_count, true)
                rv.setChronometer(R.id.w_count, SystemClock.elapsedRealtime() + (next.second - now), null, true)
            }
            // الضغط يفتح التطبيق
            val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launch != null) {
                val pi = PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
                rv.setOnClickPendingIntent(R.id.w_root, pi)
            }
            return rv
        }

        // يجدول تحديثًا عند موعد الصلاة القادمة (تنبيه غير دقيق لا يحتاج إذنًا)
        fun schedule(context: Context) {
            val sp = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val now = System.currentTimeMillis()
            val next = try { nextPrayer(JSONArray(sp.getString("prayers", "[]")), now) } catch (e: Exception) { null } ?: return
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, IslamiWidgetProvider::class.java))
            val intent = Intent(context, IslamiWidgetProvider::class.java).setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            val pi = PendingIntent.getBroadcast(context, 5001, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            am.set(AlarmManager.RTC, next.second + 2000, pi)
        }
    }
}
