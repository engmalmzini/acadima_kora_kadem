<?php

/**
 * انسخ هذا الملف على Hostinger باسم: admin_secrets.php
 * المسار: public_html/acadima/api/admin_secrets.php
 *
 * مطلوب أيضاً:
 *   public_html/acadima/private/firebase-service-account.json
 * (من Firebase Console → Service accounts → Generate new private key)
 *
 * لا ترفع admin_secrets.php ولا ملف JSON إلى git.
 */

return [
    // بيانات دخول لوحة التحكم (غيّر كلمة المرور فوراً)
    'admin_username' => 'acadima_admin',
    // أنشئ الهاش: php -r "echo password_hash('كلمة_المرور', PASSWORD_BCRYPT);"
    'admin_password_hash' => '$2y$10$LHbokcCDaqTMioVB.j/Z1.SMjpPardDb4BYipzzw7ejFM9s3bYeiG',

    // مفتاح توقيع الجلسة — سلسلة عشوائية طويلة (غيّره!)
    'session_secret' => 'CHANGE_THIS_TO_A_LONG_RANDOM_STRING',

    // كلمة المرور الافتراضية المقترحة: Acadima@Admin2026

    // Firebase (للإشعارات FCM + إدارة المنشورات من السيرفر)
    'firebase_project_id' => 'acadimakorakadem',
    'firebase_service_account' => __DIR__ . '/../private/firebase-service-account.json',
];
