<?php

declare(strict_types=1);

/**
 * إرسال إشعار FCM موجّه لمستخدم عبر Topic: user_{uid}
 *
 * POST JSON:
 * {
 *   "api_key": "...",
 *   "targetUid": "firebaseUid",
 *   "title": "...",
 *   "body": "...",
 *   "data": { "type": "follow", "route": "/user/..." }
 * }
 *
 * يتطلب وجود admin_secrets.php + ملف Service Account (نفس إعداد الأدمن).
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'method_not_allowed']);
    exit;
}

$config = require __DIR__ . '/config.php';
$raw = file_get_contents('php://input') ?: '{}';
$input = json_decode($raw, true);
if (!is_array($input)) {
    http_response_code(400);
    echo json_encode(['ok' => false, 'error' => 'invalid_json']);
    exit;
}

$apiKey = (string) ($input['api_key'] ?? '');
if ($apiKey === '' || !hash_equals((string) $config['api_key'], $apiKey)) {
    http_response_code(401);
    echo json_encode(['ok' => false, 'error' => 'unauthorized']);
    exit;
}

$targetUid = trim((string) ($input['targetUid'] ?? ''));
$title = trim((string) ($input['title'] ?? ''));
$body = trim((string) ($input['body'] ?? ''));
$data = $input['data'] ?? [];
if ($targetUid === '' || $title === '' || $body === '') {
    http_response_code(400);
    echo json_encode(['ok' => false, 'error' => 'missing_fields']);
    exit;
}
if (!preg_match('/^[A-Za-z0-9_-]{6,128}$/', $targetUid)) {
    http_response_code(400);
    echo json_encode(['ok' => false, 'error' => 'invalid_target']);
    exit;
}

$secretsPath = __DIR__ . '/admin_secrets.php';
if (!is_file($secretsPath)) {
    http_response_code(500);
    echo json_encode(['ok' => false, 'error' => 'admin_secrets_missing']);
    exit;
}
/** @var array $secrets */
$secrets = require $secretsPath;

try {
    $accessToken = fcm_access_token($secrets);
    $projectId = (string) ($secrets['firebase_project_id'] ?? 'acadimakorakadem');
    $topic = 'user_' . $targetUid;

    $stringData = [];
    if (is_array($data)) {
        foreach ($data as $k => $v) {
            $stringData[(string) $k] = is_scalar($v) ? (string) $v : json_encode($v);
        }
    }

    $payload = [
        'message' => [
            'topic' => $topic,
            'notification' => [
                'title' => mb_substr($title, 0, 120),
                'body' => mb_substr($body, 0, 240),
            ],
            'android' => [
                'priority' => 'HIGH',
                'notification' => [
                    'channel_id' => 'acadima_general',
                    'sound' => 'default',
                    'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
                ],
            ],
            'data' => $stringData,
        ],
    ];

    $url = 'https://fcm.googleapis.com/v1/projects/'
        . rawurlencode($projectId)
        . '/messages:send';

    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_POST => true,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPHEADER => [
            'Authorization: Bearer ' . $accessToken,
            'Content-Type: application/json',
        ],
        CURLOPT_POSTFIELDS => json_encode($payload, JSON_UNESCAPED_UNICODE),
        CURLOPT_TIMEOUT => 20,
    ]);
    $response = curl_exec($ch);
    $code = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    $decoded = json_decode($response ?: '{}', true);
    if ($code >= 400) {
        http_response_code(502);
        echo json_encode([
            'ok' => false,
            'error' => 'fcm_send_failed',
            'status' => $code,
            'details' => $decoded,
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    echo json_encode([
        'ok' => true,
        'topic' => $topic,
        'name' => is_array($decoded) ? ($decoded['name'] ?? null) : null,
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        'ok' => false,
        'error' => $e->getMessage(),
    ], JSON_UNESCAPED_UNICODE);
}

function fcm_access_token(array $secrets): string
{
    static $cached = null;
    if ($cached !== null && $cached['exp'] > time() + 60) {
        return $cached['token'];
    }

    $saPath = (string) ($secrets['firebase_service_account'] ?? '');
    if ($saPath === '' || !is_file($saPath)) {
        throw new RuntimeException('firebase_service_account_not_configured');
    }

    $sa = json_decode(file_get_contents($saPath) ?: '{}', true);
    if (!is_array($sa) || empty($sa['client_email']) || empty($sa['private_key'])) {
        throw new RuntimeException('invalid_service_account');
    }

    $now = time();
    $header = rtrim(strtr(base64_encode(json_encode(['alg' => 'RS256', 'typ' => 'JWT'])), '+/', '-_'), '=');
    $claim = rtrim(strtr(base64_encode(json_encode([
        'iss' => $sa['client_email'],
        'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
        'aud' => 'https://oauth2.googleapis.com/token',
        'iat' => $now,
        'exp' => $now + 3600,
    ])), '+/', '-_'), '=');

    $unsigned = $header . '.' . $claim;
    $signature = '';
    if (!openssl_sign($unsigned, $signature, $sa['private_key'], OPENSSL_ALGO_SHA256)) {
        throw new RuntimeException('jwt_sign_failed');
    }
    $jwt = $unsigned . '.' . rtrim(strtr(base64_encode($signature), '+/', '-_'), '=');

    $ch = curl_init('https://oauth2.googleapis.com/token');
    curl_setopt_array($ch, [
        CURLOPT_POST => true,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPHEADER => ['Content-Type: application/x-www-form-urlencoded'],
        CURLOPT_POSTFIELDS => http_build_query([
            'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion' => $jwt,
        ]),
        CURLOPT_TIMEOUT => 20,
    ]);
    $response = curl_exec($ch);
    curl_close($ch);

    $data = json_decode($response ?: '{}', true);
    if (!is_array($data) || empty($data['access_token'])) {
        throw new RuntimeException('firebase_token_failed');
    }

    $cached = ['token' => $data['access_token'], 'exp' => $now + 3500];
    return $cached['token'];
}
