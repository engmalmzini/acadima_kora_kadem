# أول إصدار على Google Play — أكاديمية تدريب كرة القدم

**الحزمة:** `com.engalmzinifes.footballacadime`  
**الإصدار الحالي:** `1.0.0+1` (من `pubspec.yaml`)

---

## الخطوة 1 — إنشاء مفتاح التوقيع (Keystore)

افتح **PowerShell** أو **CMD** ونفّذ (غيّر كلمات المرور):

```powershell
cd "d:\Androied studio bro\acadima_kora_kadem\android"

keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

سيُطلب منك:

| الحقل | مثال |
|--------|------|
| كلمة مرور الـ keystore | احفظها في مكان آمن |
| الاسم | Mohammed Al-Mazini |
| الوحدة التنظيمية | Development |
| المؤسسة | Football Training Academy |
| المدينة / الدولة | حسب موقعك |

> **مهم:** احفظ `upload-keystore.jks` وكلمات المرور — **لا يمكن استردادها**. بدونها لن تستطيع تحديث التطبيق لاحقاً.

---

## الخطوة 2 — ملف key.properties

1. انسخ `android/key.properties.example` إلى `android/key.properties`
2. املأ القيم:

```properties
storePassword=كلمة_مرور_الـ_keystore
keyPassword=كلمة_مرور_المفتاح
keyAlias=upload
storeFile=../upload-keystore.jks
```

---

## الخطوة 3 — SHA fingerprints (Firebase + Google Sign-In)

> **سبب الخطأ `ApiException: 10` بعد التنزيل من المتجر:**  
> Google Play يوقّع التطبيق بـ **App signing key** مختلفة عن مفتاح الرفع (upload).  
> يجب إضافة **كل** البصمات التالية لتطبيق Android ذي الحزمة الصحيحة فقط:  
> `com.engalmzinifes.footballacadime`  
> (وليس أي applicationId قديم مثل `...acadima_kora_kadem`)

### أ) من Google Play Console (الأهم لإصدار المتجر)

1. [Play Console](https://play.google.com/console) → تطبيقك  
2. **الإصدار → الإعداد → توقيع التطبيق** (Release → Setup → App signing)  
3. انسخ **SHA-1** و **SHA-256** من:
   - **App signing key certificate** ← هذا ما يستخدمه المستخدمون من المتجر
   - **Upload key certificate** ← مفتاح الرفع المحلي

### ب) مفتاح الرفع المحلي (إن وُجد)

```powershell
keytool -list -v -keystore upload-keystore.jks -alias upload
```

### ج) مفتاح Debug (للتطوير على الجهاز)

```powershell
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

### د) أضفها في Firebase ثم أعد تنزيل الملف

1. [Firebase Console](https://console.firebase.google.com) → Project settings  
2. تطبيق Android: **`com.engalmzinifes.footballacadime`**  
3. **Add fingerprint** لكل SHA-1 (وSHA-256 إن أمكن) من أ + ب + ج  
4. حمّل **google-services.json** الجديد وضعه في `android/app/`  
5. تأكد أن الملف يحتوي `oauth_client` من نوع Android (`client_type: 1`) لهذه الحزمة  

بعد إضافة بصمة **App signing key** في Firebase، تسجيل Google من نسخة المتجر يعمل عادة **بدون** رفع تحديث جديد (قد يحتاج دقائق حتى ينتشر الإعداد).

---

## الخطوة 4 — بناء ملف AAB للنشر

```powershell
cd "d:\Androied studio bro\acadima_kora_kadem"
flutter clean
flutter pub get
flutter build appbundle --release
```

الملف الناتج:

```
build\app\outputs\bundle\release\app-release.aab
```

---

## الخطوة 5 — Google Play Console

1. [play.google.com/console](https://play.google.com/console)
2. أنشئ التطبيق (إن لم يكن موجوداً) بنفس الحزمة: `com.engalmzinifes.footballacadime`
3. **الإعداد → توقيع التطبيق** → فعّل **توقيع التطبيق من Google Play** (موصى به)
4. **الاختبار → اختبار داخلي** (أو إنتاج) → **إنشاء إصدار جديد**
5. ارفع `app-release.aab`
6. أضف ملاحظات الإصدار
7. **مراجعة وإطلاق**

---

## قبل النشر — تحقق

- [ ] `google-services.json` في `android/app/`
- [ ] SHA-1 لـ **release** مضاف في Firebase
- [ ] سياسة الخصوصية: رابط يعمل
- [ ] حذف الحساب: `https://tixorat.shop/acadima/delete-account.html`
- [ ] أمان البيانات مكتمل في Play Console
- [ ] أيقونة + لقطات شاشة
- [ ] استبدال **AdMob test ID** بمفتاحك الحقيقي في `android/app/src/main/res/values/strings.xml`
- [ ] OneSignal + Firebase Service Account مرفوعان

---

## تحديثات لاحقة

في `pubspec.yaml` زِد الرقم بعد `+` في كل إصدار:

```yaml
version: 1.0.1+2   # 1.0.1 للمستخدم، 2 لـ versionCode
```

ثم أعد `flutter build appbundle --release`.
