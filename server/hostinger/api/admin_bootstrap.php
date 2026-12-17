<?php

declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, X-Admin-Token');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function admin_json_response(array $payload, int $code = 200): void
{
    http_response_code($code);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
    exit;
}

function admin_load_secrets(): array
{
    $path = __DIR__ . '/admin_secrets.php';
    if (!is_file($path)) {
        admin_json_response([
            'ok' => false,
            'error' => 'admin_secrets.php missing. Copy admin_secrets.example.php',
        ], 500);
    }

    /** @var array $secrets */
    $secrets = require $path;
    return $secrets;
}

function admin_config_path(): string
{
    return __DIR__ . '/../data/app_config.json';
}

function admin_read_app_config(): array
{
    $path = admin_config_path();
    if (!is_file($path)) {
        return ['adsEnabled' => true, 'updatedAt' => gmdate('c')];
    }

    $raw = file_get_contents($path);
    $data = json_decode($raw ?: '{}', true);
    if (!is_array($data)) {
        return ['adsEnabled' => true, 'updatedAt' => gmdate('c')];
    }

    return [
        'adsEnabled' => (bool) ($data['adsEnabled'] ?? true),
        'updatedAt' => (string) ($data['updatedAt'] ?? gmdate('c')),
    ];
}

function admin_write_app_config(bool $adsEnabled): array
{
    $path = admin_config_path();
    $dir = dirname($path);
    if (!is_dir($dir)) {
        mkdir($dir, 0755, true);
    }

    $data = [
        'adsEnabled' => $adsEnabled,
        'updatedAt' => gmdate('c'),
    ];
    file_put_contents($path, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE));

    return $data;
}

function admin_make_token(string $username, array $secrets): string
{
    $exp = time() + 60 * 60 * 12; // 12 hours
    $payload = $username . '|' . $exp;
    $sig = hash_hmac('sha256', $payload, (string) $secrets['session_secret']);
    return base64_encode($payload . '|' . $sig);
}

function admin_verify_token(?string $token, array $secrets): ?string
{
    if ($token === null || $token === '') {
        return null;
    }

    $decoded = base64_decode($token, true);
    if ($decoded === false) {
        return null;
    }

    $parts = explode('|', $decoded);
    if (count($parts) !== 3) {
        return null;
    }

    [$username, $exp, $sig] = $parts;
    if (!is_numeric($exp) || (int) $exp < time()) {
        return null;
    }

    $expected = hash_hmac('sha256', $username . '|' . $exp, (string) $secrets['session_secret']);
    if (!hash_equals($expected, $sig)) {
        return null;
    }

    return $username;
}

function admin_require_auth(array $secrets): string
{
    $token = $_SERVER['HTTP_X_ADMIN_TOKEN'] ?? null;
    if ($token === null && isset($_POST['token'])) {
        $token = (string) $_POST['token'];
    }
    if ($token === null) {
        $input = json_decode(file_get_contents('php://input') ?: '{}', true);
        if (is_array($input) && isset($input['token'])) {
            $token = (string) $input['token'];
        }
    }

    $username = admin_verify_token(is_string($token) ? $token : null, $secrets);
    if ($username === null) {
        admin_json_response(['ok' => false, 'error' => 'unauthorized'], 401);
    }

    return $username;
}

function admin_input(): array
{
    $raw = file_get_contents('php://input');
    $json = json_decode($raw ?: '{}', true);
    return is_array($json) ? $json : [];
}
