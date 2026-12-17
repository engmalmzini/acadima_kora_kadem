<?php

/**
 * إعدادات رفع وسائط التطبيق (منشورات + فيديوهات تمارين).
 * يجب أن يطابق api_key القيمة في HostingerConfig.uploadApiKey (Flutter).
 *
 * انسخ إلى Hostinger: public_html/.../acadima/api/config.php
 * وأنشئ المجلد: ../uploads/training/  (صلاحيات 755 أو 775)
 *
 * المنشورات تبقى كما هي في uploads/posts/ — لا يتغيّر مسارها.
 */

// المفتاح الثابت — يعمل حتى لو لم يُقرأ .env على Hostinger.
const ACADIMA_API_KEY = '852243e73aebb436727bbc23d079cdd54c9f8480ea94a6f7';
const ACADIMA_DEFAULT_APP_URL = 'https://tixorat.shop';

function acadima_env(string $key, ?string $default = null): ?string
{
    static $vars = null;

    if ($vars === null) {
        $vars = [];
        $candidates = [
            dirname(__DIR__, 3) . DIRECTORY_SEPARATOR . '.env',
            dirname(__DIR__, 4) . DIRECTORY_SEPARATOR . '.env',
            ($_SERVER['DOCUMENT_ROOT'] ?? '') . DIRECTORY_SEPARATOR . '..' . DIRECTORY_SEPARATOR . '.env',
        ];

        foreach ($candidates as $envPath) {
            $envPath = realpath($envPath) ?: $envPath;
            if (! is_readable($envPath)) {
                continue;
            }

            foreach (file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
                $line = trim($line);
                if ($line === '' || str_starts_with($line, '#') || ! str_contains($line, '=')) {
                    continue;
                }

                [$name, $value] = explode('=', $line, 2);
                $vars[trim($name)] = trim($value, " \t\"'");
            }
            break;
        }
    }

    return $vars[$key] ?? $default;
}

$appUrl = rtrim((string) acadima_env('APP_URL', ACADIMA_DEFAULT_APP_URL), '/');

$envKey = (string) acadima_env('ACADIMA_UPLOAD_API_KEY', '');
$apiKey = ACADIMA_API_KEY;
if (
    $envKey !== '' &&
    $envKey !== 'CHANGE_THIS_SECRET_KEY' &&
    strlen($envKey) >= 32
) {
    $apiKey = $envKey;
}

$postsDir = __DIR__ . '/../uploads/posts/';
$postsUrl = $appUrl . '/acadima/uploads/posts/';

return [
    'api_key' => $apiKey,

    // توافق مع upload.php القديم (مفاتيح مسطّحة) — المنشورات كما هي
    'upload_dir' => $postsDir,
    'public_base_url' => $postsUrl,

    // الصيغة الجديدة: مجلد لكل نوع
    'folders' => [
        'posts' => [
            'upload_dir' => $postsDir,
            'public_base_url' => $postsUrl,
            'images_only' => false,
        ],
        'profiles' => [
            'upload_dir' => __DIR__ . '/../uploads/profiles/',
            'public_base_url' => $appUrl . '/acadima/uploads/profiles/',
            'images_only' => true,
        ],
        'training' => [
            'upload_dir' => __DIR__ . '/../uploads/training/',
            'public_base_url' => $appUrl . '/acadima/uploads/training/',
            'images_only' => false,
        ],
    ],

    'max_image_bytes' => 10 * 1024 * 1024,
    'max_video_bytes' => 50 * 1024 * 1024,
    'allowed_image_types' => ['image/jpeg', 'image/png', 'image/webp', 'image/gif'],
    'allowed_video_types' => ['video/mp4', 'video/quicktime', 'video/webm', 'video/3gpp'],
];
