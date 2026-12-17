ضع هنا ملف Firebase Service Account بعد تنزيله من:

Firebase Console → Project settings → Service accounts → Generate new private key

أعد تسمية الملف إلى:
  firebase-service-account.json

المسار على Hostinger يجب أن يكون:
  public_html/acadima/private/firebase-service-account.json

ثم انسخ:
  server/hostinger/api/admin_secrets.example.php
إلى Hostinger باسم:
  public_html/acadima/api/admin_secrets.php

ولا ترفع هذين الملفين إلى Git.
