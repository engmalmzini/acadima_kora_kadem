# الإصدار 1.0.3 (build 4)

## ما الجديد

### المجتمع
- منع إدراج الروابط في المنشورات (عند الإنشاء والتعديل)
- تعطيل زر النشر تلقائياً عند وجود رابط في النص
- حماية إضافية عبر قواعد Firestore (انشر `firestore.rules` من Firebase Console)

### إنشاء الحساب
- إزالة اختيار المركز — يُؤخذ تلقائياً من المركز المختار عند دخول التطبيق
- إزالة رفع الصورة من صفحة التسجيل
- بعد إنشاء الحساب: الانتقال للملف الشخصي ثم صفحة إضافة الصورة
- تحسين تصميم صفحة التسجيل (نموذج منظم، رسائل خطأ أوضح)
- زر Google في الأسفل مع أيقونة Google الرسمية

### الملف الشخصي
- إصلاح رفع صورة الملف الشخصي (نفس آلية رفع وسائط المنشورات)
- رسالة ترحيب عند إعداد الصورة بعد التسجيل

### إصلاحات
- إصلاح خطأ بناء في شاشة تفاصيل المنشور

---

## English (Google Play)

**Version 1.0.3**

- Block links in community posts (create & edit)
- Registration: position auto-filled from onboarding; photo setup moved to profile after sign-up
- Redesigned sign-up screen; official Google sign-in button at bottom
- Fixed profile photo upload (same pipeline as post media)
- Bug fix: post detail screen build error

---

## Build

```bash
flutter build appbundle --release
```

- **versionName:** 1.0.3  
- **versionCode:** 6
