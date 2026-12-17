<?php

declare(strict_types=1);

function firestore_access_token(array $secrets): string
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
        'scope' => 'https://www.googleapis.com/auth/datastore',
        'aud' => 'https://oauth2.googleapis.com/token',
        'iat' => $now,
        'exp' => $now + 3600,
    ])), '+/', '-_'), '=');

    $unsigned = $header . '.' . $claim;
    $signature = '';
    openssl_sign($unsigned, $signature, $sa['private_key'], OPENSSL_ALGO_SHA256);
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
    ]);
    $response = curl_exec($ch);
    curl_close($ch);

    $data = json_decode($response ?: '{}', true);
    if (!is_array($data) || empty($data['access_token'])) {
        throw new RuntimeException('firebase_token_failed');
    }

    $cached = ['token' => $data['access_token'], 'exp' => $now + 3500];
    return $data['access_token'];
}

function firestore_project_id(array $secrets): string
{
    return (string) ($secrets['firebase_project_id'] ?? 'acadimakorakadem');
}

function firestore_base_url(array $secrets): string
{
    return 'https://firestore.googleapis.com/v1/projects/'
        . rawurlencode(firestore_project_id($secrets))
        . '/databases/(default)/documents';
}

function firestore_request(array $secrets, string $method, string $path, ?array $body = null): array
{
    $token = firestore_access_token($secrets);
    $url = firestore_base_url($secrets) . '/' . ltrim($path, '/');

    $ch = curl_init($url);
    $headers = [
        'Authorization: Bearer ' . $token,
        'Content-Type: application/json',
    ];
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
    curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
    if ($body !== null) {
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
    }
    $response = curl_exec($ch);
    $code = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    $decoded = json_decode($response ?: '{}', true);
    if ($code >= 400) {
        throw new RuntimeException('firestore_error_' . $code);
    }

    return is_array($decoded) ? $decoded : [];
}

function fs_encode_value($value): array
{
    if (is_bool($value)) {
        return ['booleanValue' => $value];
    }
    if (is_int($value)) {
        return ['integerValue' => (string) $value];
    }
    if (is_float($value)) {
        return ['doubleValue' => $value];
    }
    if (is_array($value)) {
        $fields = [];
        foreach ($value as $k => $v) {
            $fields[(string) $k] = fs_encode_value($v);
        }
        return ['mapValue' => ['fields' => $fields]];
    }
    return ['stringValue' => (string) $value];
}

function fs_decode_value(array $value)
{
    if (isset($value['stringValue'])) {
        return $value['stringValue'];
    }
    if (isset($value['booleanValue'])) {
        return (bool) $value['booleanValue'];
    }
    if (isset($value['integerValue'])) {
        return (int) $value['integerValue'];
    }
    if (isset($value['doubleValue'])) {
        return (float) $value['doubleValue'];
    }
    if (isset($value['timestampValue'])) {
        return $value['timestampValue'];
    }
    if (isset($value['mapValue']['fields'])) {
        return fs_decode_fields($value['mapValue']['fields']);
    }
    if (isset($value['arrayValue']['values'])) {
        $out = [];
        foreach ($value['arrayValue']['values'] as $item) {
            $out[] = fs_decode_value($item);
        }
        return $out;
    }
    if (array_key_exists('nullValue', $value)) {
        return null;
    }
    return null;
}

function fs_decode_fields(array $fields): array
{
    $out = [];
    foreach ($fields as $key => $val) {
        if (is_array($val)) {
            $out[$key] = fs_decode_value($val);
        }
    }
    return $out;
}

function fs_doc_to_array(?array $doc): ?array
{
    if ($doc === null || !isset($doc['fields'])) {
        return null;
    }
    $name = (string) ($doc['name'] ?? '');
    $parts = explode('/', $name);
    $id = end($parts) ?: '';
    return array_merge(fs_decode_fields($doc['fields']), ['id' => $id]);
}

function firestore_list_collection(array $secrets, string $collection, int $pageSize = 80): array
{
    $url = firestore_base_url($secrets) . '/' . rawurlencode($collection) . '?pageSize=' . $pageSize;
    $token = firestore_access_token($secrets);
    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPHEADER => [
            'Authorization: Bearer ' . $token,
        ],
    ]);
    $response = curl_exec($ch);
    curl_close($ch);
    $data = json_decode($response ?: '{}', true);
    $docs = [];
    foreach (($data['documents'] ?? []) as $doc) {
        $row = fs_doc_to_array($doc);
        if ($row !== null) {
            $docs[] = $row;
        }
    }
    return $docs;
}

function firestore_patch_fields(array $secrets, string $path, array $fields): void
{
    $encoded = [];
    foreach ($fields as $key => $value) {
        $encoded[$key] = fs_encode_value($value);
    }

    $mask = [];
    foreach (array_keys($fields) as $key) {
        $mask[] = 'updateMask.fieldPaths=' . rawurlencode((string) $key);
    }
    $query = implode('&', $mask);
    $url = firestore_base_url($secrets) . '/' . ltrim($path, '/') . '?' . $query;

    $token = firestore_access_token($secrets);
    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_CUSTOMREQUEST => 'PATCH',
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPHEADER => [
            'Authorization: Bearer ' . $token,
            'Content-Type: application/json',
        ],
        CURLOPT_POSTFIELDS => json_encode(['fields' => $encoded]),
    ]);
    curl_exec($ch);
    $code = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    if ($code >= 400) {
        throw new RuntimeException('firestore_patch_failed_' . $code);
    }
}

function firestore_get_doc(array $secrets, string $path): ?array
{
    try {
        $doc = firestore_request($secrets, 'GET', $path);
        return fs_doc_to_array($doc);
    } catch (Throwable $e) {
        return null;
    }
}
