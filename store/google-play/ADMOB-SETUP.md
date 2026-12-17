# إعداد Google AdMob

التطبيق يستخدم **AdMob فقط** (بدون Appodeal). الحزمة:

`com.engalmzinifes.footballacadime`

---

## 1. إنشاء التطبيق في AdMob

1. افتح [AdMob Console](https://admob.google.com)
2. **Apps → Add app**
3. اختر **Android**
4. اسم التطبيق: **Football Training Academy** (أو الاسم العربي)
5. الحزمة: `com.engalmzinifes.footballacadime`
6. انسخ **App ID** (شكل: `ca-app-pub-XXXXXXXX~YYYYYYYY`)

---

## 2. إنشاء وحدات الإعلان

أنشئ وحدتين:

| النوع | الاستخدام في التطبيق |
|-------|----------------------|
| **Banner** | شريط أعلى الشاشة الرئيسية |
| **Interstitial** | بعد إكمال التمرين |

انسخ **Ad unit ID** لكل وحدة (شكل: `ca-app-pub-XXXXXXXX/ZZZZZZZZ`).

---

## 3. وضع المفاتيح في المشروع

### أ) `lib/core/constants/admob_config.dart`

```dart
static const String androidAppId = 'ca-app-pub-XXXX~YYYY';
static const String bannerAdUnitId = 'ca-app-pub-XXXX/111';
static const String interstitialAdUnitId = 'ca-app-pub-XXXX/222';
```

### ب) `android/app/src/main/res/values/strings.xml`

يجب أن يطابق `admob_app_id` نفس **App ID**:

```xml
<string name="admob_app_id">ca-app-pub-XXXX~YYYY</string>
```

> **مهم:** App ID في `strings.xml` و `admob_config.dart` يجب أن يكونا متطابقين.

---

## 4. ربط Firebase (موصى به)

في AdMob: **App settings → Linked services → Link Firebase**

- مشروع Firebase: `acadimakorakadem`
- أضف **SHA-1** لتوقيع الإصدار (release) في Firebase Console

---

## 5. الاختبار قبل النشر

أثناء التطوير يمكن الإبقاء على **مفاتيح الاختبار** من Google (موجودة حالياً):

| المفتاح | القيمة |
|---------|--------|
| App ID | `ca-app-pub-3940256099942544~3347511713` |
| Banner | `ca-app-pub-3940256099942544/6300978111` |
| Interstitial | `ca-app-pub-3940256099942544/1033173712` |

**قبل رفع AAB على Play:** استبدلها بمفاتيحك الحقيقية.

---

## 6. Google Play Console — أمان البيانات

في نموذج **Data safety**:

- **Does your app contain ads?** → نعم
- **Advertising ID** → قد يُجمع (للإعلانات)
- **Approximate location** → قد يُجمع عبر SDK الإعلانات (حسب Google)

---

## 7. التحكم من لوحة الإدارة

يمكن تشغيل/إيقاف الإعلانات من لوحة الإدارة (Firestore `app_config`) دون تحديث التطبيق.

---

## 8. إعادة البناء

بعد إزالة Appodeal، حجم AAB ينخفض بشكل كبير (~96 MB أقل من مكتبات الوساطة).

```bash
flutter clean
flutter pub get
flutter build appbundle --release
```
