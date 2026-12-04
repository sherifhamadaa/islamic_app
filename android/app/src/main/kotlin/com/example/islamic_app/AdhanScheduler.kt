package com.example.islamic_app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

// جدولة الأذان: تنبيهات دقيقة عبر AlarmManager تعرض إشعارًا بصوت الأذان
object AdhanScheduler {
    private const val PREFS = "islami_adhan_native" // ملف حفظ الجدول
    private const val KEY = "schedule" // مفتاح الجدول

    fun channelId(raw: String) = "adhan_v1_$raw" // قناة مستقلة لكل صوت (صوت القناة لا يتغير بعد إنشائها)

    fun canExact(ctx: Context): Boolean { // هل يسمح النظام بالتنبيه الدقيق
        if (Build.VERSION.SDK_INT < 31) return true
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return am.canScheduleExactAlarms()
    }

    private fun pending(ctx: Context, id: Int, name: String, raw: String): PendingIntent { // نية البث للتنبيه
        val i = Intent(ctx, AdhanReceiver::class.java).putExtra("id", id).putExtra("name", name).putExtra("raw", raw)
        return PendingIntent.getBroadcast(ctx, id, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun setAlarm(ctx: Context, id: Int, t: Long, name: String, raw: String) { // يضبط تنبيهًا واحدًا
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val p = pending(ctx, id, name, raw)
        try {
            if (canExact(ctx)) am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, t, p)
            else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, t, p)
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, t, p)
        }
    }

    private fun load(ctx: Context): JSONArray = // الجدول المحفوظ
        try { JSONArray(ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, "[]")) } catch (e: Exception) { JSONArray() }

    fun cancelAll(ctx: Context) { // يلغي كل التنبيهات المحفوظة
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val old = load(ctx)
        for (k in 0 until old.length()) {
            val o = old.getJSONObject(k)
            am.cancel(pending(ctx, o.getInt("id"), o.optString("n"), o.optString("raw")))
        }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, "[]").apply()
    }

    fun schedule(ctx: Context, items: JSONArray, raw: String) { // يستبدل الجدول كاملًا
        cancelAll(ctx)
        val now = System.currentTimeMillis()
        val saved = JSONArray()
        for (k in 0 until items.length()) {
            val o = items.getJSONObject(k)
            val t = o.getLong("t")
            if (t <= now) continue
            setAlarm(ctx, o.getInt("id"), t, o.getString("n"), raw)
            saved.put(JSONObject().put("id", o.getInt("id")).put("t", t).put("n", o.getString("n")).put("raw", raw))
        }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, saved.toString()).apply()
    }

    fun scheduleTest(ctx: Context, raw: String) { // تنبيه تجريبي بعد ثوانٍ دون المساس بالجدول
        setAlarm(ctx, 900001, System.currentTimeMillis() + 6000, "الاختبار", raw)
    }

    fun reschedule(ctx: Context) { // بعد إعادة تشغيل الجهاز أو تحديث التطبيق
        val now = System.currentTimeMillis()
        val list = load(ctx)
        for (k in 0 until list.length()) {
            val o = list.getJSONObject(k)
            if (o.getLong("t") > now) setAlarm(ctx, o.getInt("id"), o.getLong("t"), o.optString("n"), o.optString("raw"))
        }
    }

    @Suppress("DEPRECATION")
    fun show(ctx: Context, id: Int, name: String, raw: String) { // يعرض إشعار الأذان بصوته
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val resId = ctx.resources.getIdentifier(raw, "raw", ctx.packageName)
        val uri = Uri.parse("android.resource://${ctx.packageName}/$resId")
        val attrs = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()
        val chId = channelId(raw)
        if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(chId) == null) {
            val ch = NotificationChannel(chId, "الأذان", NotificationManager.IMPORTANCE_HIGH)
            ch.setSound(uri, attrs)
            ch.enableVibration(true)
            nm.createNotificationChannel(ch)
        }
        val open = PendingIntent.getActivity(
            ctx, 0, Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val stop = PendingIntent.getBroadcast(
            ctx, id + 500000, Intent(ctx, AdhanStopReceiver::class.java).putExtra("id", id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val b = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(ctx, chId) else Notification.Builder(ctx)
        b.setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle("حان الآن موعد صلاة $name")
            .setContentText("حيّ على الصلاة")
            .setContentIntent(open)
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_ALARM)
            .addAction(Notification.Action.Builder(Icon.createWithResource(ctx, R.drawable.ic_stat_adhan), "إيقاف الأذان", stop).build())
        if (Build.VERSION.SDK_INT < 26) b.setSound(uri, AudioManager.STREAM_ALARM).setPriority(Notification.PRIORITY_HIGH)
        nm.notify(id, b.build())
    }
}

class AdhanReceiver : BroadcastReceiver() { // يستقبل التنبيه وقت الصلاة
    override fun onReceive(ctx: Context, intent: Intent) {
        AdhanScheduler.show(ctx, intent.getIntExtra("id", 0), intent.getStringExtra("name") ?: "الصلاة", intent.getStringExtra("raw") ?: "adhan_1")
    }
}

class AdhanStopReceiver : BroadcastReceiver() { // زر إيقاف الأذان
    override fun onReceive(ctx: Context, intent: Intent) {
        (ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(intent.getIntExtra("id", 0))
    }
}

class AdhanBootReceiver : BroadcastReceiver() { // إعادة الجدولة بعد التشغيل
    override fun onReceive(ctx: Context, intent: Intent) {
        AdhanScheduler.reschedule(ctx)
    }
}
