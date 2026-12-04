import 'package:flutter/material.dart'; // مكتبة فلاتر الأساسية

// طبقة زخرفة نجمية هندسية خافتة تتكرر خلف المحتوى
class IslamiPattern extends StatelessWidget { // ودجت بدون حالة
  const IslamiPattern({super.key, this.opacity = 1}); // الشفافية الافتراضية كاملة لأن الصورة نفسها خافتة

  final double opacity; // معامل شفافية إضافي لتخفيف الزخرفة عند الحاجة

  @override // تجاوز دالة البناء
  Widget build(BuildContext context) { // بناء الودجت
    return IgnorePointer( // لا تعترض اللمس فوق المحتوى
      child: Opacity( // تطبيق الشفافية
        opacity: opacity.clamp(0.0, 1.0), // حصر القيمة بين صفر وواحد
        child: DecoratedBox( // صندوق بخلفية صورة
          decoration: const BoxDecoration( // الزخرفة
            image: DecorationImage( // صورة الخلفية
              image: AssetImage('assets/islami/visual/girih_pattern.png'), // ملف النمط النجمي
              repeat: ImageRepeat.repeat, // تكرار في الاتجاهين
              scale: 2.2, // تصغير البلاطة لتناسب الشاشة
              onError: _ignore, // تجاهل الخطأ لو الملف ناقص فيظهر التصميم الحالي بدون زخرفة
            ), // نهاية صورة الخلفية
          ), // نهاية الزخرفة
          child: const SizedBox.expand(), // يملأ المساحة المتاحة
        ), // نهاية الصندوق
      ), // نهاية الشفافية
    ); // نهاية تجاهل اللمس
  } // نهاية البناء
} // نهاية الكلاس

void _ignore(Object error, StackTrace? stack) {} // دالة فارغة تبتلع أخطاء تحميل الصورة
