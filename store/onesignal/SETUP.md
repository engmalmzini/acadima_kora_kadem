# إعداد OneSignal للتطبيق

## نوع الإشعارات

إشعارات **عامة** لجميع من ثبّت التطبيق ووافق على الإشعارات — **بلا ربط بحسابات** Firebase.
كل جهاز يُسجَّل تلقائياً في OneSignal عند فتح التطبيق.

## 1. ربط Firebase بـ OneSignal (مرة واحدة)

1. افتح [OneSignal Dashboard](https://dashboard.onesignal.com)
2. اختر التطبيق **Foot Ball Acadimy**
3. اذهب إلى **Settings → Platforms → Google Android (FCM)**
4. اختر **Firebase Service Account**
5. ارفع ملف Service Account من Firebase
6. احفظ التغييرات

> **مهم:** لا تضع ملف Service Account داخل المشروع أو Git.

## 2. App ID (مُضمّن في التطبيق)

```
402f943e-586f-42f3-81b6-0be416478399
```

## 3. إرسال إشعار لجميع المستخدمين

1. في OneSignal: **Messages → Push → New Push**
2. اختر الجمهور: **All Subscribed Users** (أو **Send to All**)
3. اكتب العنوان والنص وأرسل

سيصل الإشعار لكل من:
- فتح التطبيق ووافق على الإشعارات
- مسجّل دخول أو ضيف أو بدون حساب

## 4. اختبار

1. شغّل التطبيق على جهاز Android حقيقي
2. وافق على إذن الإشعارات
3. في OneSignal: **Audience → All Users** — تأكد من ظهور جهازك
4. أرسل إشعار تجريبي

## 5. iOS (اختياري لاحقاً)

يتطلب إعداد APNs في OneSignal + Push Notifications capability في Xcode.
