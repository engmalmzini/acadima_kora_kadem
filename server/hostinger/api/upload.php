<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, X-Academia-Api-Key');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'POST only']);
    exit;
}

$config = require __DIR__ . '/config.php';

$apiKey = $_POST['api_key'] ?? '';
if ($apiKey === '') {
    $apiKey = $_SERVER['HTTP_X_ACADIMA_API_KEY'] ?? '';
}
if ($apiKey === '' || !hash_equals((string) $config['api_key'], $apiKey)) {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'مفتاح غير صالح']);
    exit;
}

$folder = preg_replace('/[^a-zA-Z0-9_-]/', '', $_POST['folder'] ?? '');

// الصيغة الجديدة: folders[posts|profiles|training]
$folderConfig = $config['folders'][$folder] ?? null;

// توافق مع config.php القديم (مفاتيح مسطّحة فقط): أي طلب → posts
if ($folderConfig === null && isset($config['upload_dir'], $config['public_base_url'])) {
    if ($folder === '' || $folder === 'posts') {
        $folderConfig = [
            'upload_dir' => $config['upload_dir'],
            'public_base_url' => $config['public_base_url'],
            'images_only' => false,
        ];
    }
}

if ($folderConfig === null) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'مجلد غير مسموح']);
    exit;
}

if (!isset($_FILES['file']) || $_FILES['file']['error'] !== UPLOAD_ERR_OK) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'لم يُستلم ملف']);
    exit;
}

$file = $_FILES['file'];
$fileId = preg_replace('/[^a-zA-Z0-9_-]/', '', $_POST['file_id'] ?? '');
if ($fileId === '') {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'معرّف الملف مطلوب']);
    exit;
}

$mime = mime_content_type($file['tmp_name']) ?: $file['type'];
$isImage = in_array($mime, $config['allowed_image_types'], true);
$isVideo = in_array($mime, $config['allowed_video_types'], true);

if (!empty($folderConfig['images_only']) && !$isImage) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'صور فقط في هذا المجلد']);
    exit;
}

if (!$isImage && !$isVideo) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'نوع الملف غير مسموح']);
    exit;
}

$maxBytes = $isVideo ? $config['max_video_bytes'] : $config['max_image_bytes'];
if ($file['size'] > $maxBytes) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'حجم الملف كبير جداً']);
    exit;
}

$ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
$allowedExt = ['jpg', 'jpeg', 'png', 'webp', 'gif', 'mp4', 'mov', 'webm', '3gp'];
if (!in_array($ext, $allowedExt, true)) {
    $ext = $isVideo ? 'mp4' : 'jpg';
}
if ($ext === 'jpeg') {
    $ext = 'jpg';
}

$uploadDir = $folderConfig['upload_dir'];
if (!is_dir($uploadDir) && !mkdir($uploadDir, 0755, true)) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'تعذّر إنشاء مجلد الرفع']);
    exit;
}

$targetName = $fileId . '.' . $ext;
$targetPath = $uploadDir . $targetName;

if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'فشل حفظ الملف']);
    exit;
}

$publicUrl = rtrim($folderConfig['public_base_url'], '/') . '/' . $targetName;

echo json_encode([
    'success' => true,
    'url' => $publicUrl,
    'file' => $targetName,
]);
