<?php

declare(strict_types=1);

require __DIR__ . '/admin_bootstrap.php';
require __DIR__ . '/firestore_admin.php';

$secrets = admin_load_secrets();
$input = admin_input();
$action = (string) ($input['action'] ?? $_GET['action'] ?? '');

try {
    if ($action === 'login') {
        $username = trim((string) ($input['username'] ?? ''));
        $password = (string) ($input['password'] ?? '');
        $expectedUser = (string) ($secrets['admin_username'] ?? '');
        $hash = (string) ($secrets['admin_password_hash'] ?? '');

        if ($username === '' || $password === '' || $expectedUser === '' || $hash === '') {
            admin_json_response(['ok' => false, 'error' => 'invalid_credentials'], 401);
        }

        if ($username !== $expectedUser || !password_verify($password, $hash)) {
            admin_json_response(['ok' => false, 'error' => 'invalid_credentials'], 401);
        }

        admin_json_response([
            'ok' => true,
            'token' => admin_make_token($username, $secrets),
            'username' => $username,
        ]);
    }

    admin_require_auth($secrets);

    switch ($action) {
        case 'get_ads_config':
            $config = admin_read_app_config();
            admin_json_response(['ok' => true, ...$config]);

        case 'set_ads_enabled':
            $enabled = (bool) ($input['adsEnabled'] ?? false);
            $config = admin_write_app_config($enabled);
            admin_json_response(['ok' => true, ...$config]);

        case 'list_posts':
            $posts = firestore_list_collection($secrets, 'posts', 100);
            usort($posts, static function ($a, $b) {
                return strcmp((string) ($b['createdAt'] ?? ''), (string) ($a['createdAt'] ?? ''));
            });
            admin_json_response(['ok' => true, 'posts' => $posts]);

        case 'get_post':
            $postId = (string) ($input['postId'] ?? '');
            if ($postId === '') {
                admin_json_response(['ok' => false, 'error' => 'missing_post_id'], 400);
            }
            $post = firestore_get_doc($secrets, 'posts/' . rawurlencode($postId));
            admin_json_response(['ok' => true, 'post' => $post]);

        case 'update_post':
            $postId = (string) ($input['postId'] ?? '');
            $fields = $input['fields'] ?? null;
            if ($postId === '' || !is_array($fields) || $fields === []) {
                admin_json_response(['ok' => false, 'error' => 'invalid_payload'], 400);
            }
            $allowed = ['content', 'isDeleted', 'isPublished', 'isUnderReview', 'category'];
            $patch = [];
            foreach ($allowed as $key) {
                if (array_key_exists($key, $fields)) {
                    $patch[$key] = $fields[$key];
                }
            }
            if ($patch === []) {
                admin_json_response(['ok' => false, 'error' => 'no_allowed_fields'], 400);
            }
            firestore_patch_fields($secrets, 'posts/' . rawurlencode($postId), $patch);
            admin_json_response(['ok' => true]);

        case 'delete_post':
            $postId = (string) ($input['postId'] ?? '');
            if ($postId === '') {
                admin_json_response(['ok' => false, 'error' => 'missing_post_id'], 400);
            }
            firestore_patch_fields($secrets, 'posts/' . rawurlencode($postId), [
                'isDeleted' => true,
                'isPublished' => false,
            ]);
            firestore_patch_fields($secrets, 'admin_queue/' . rawurlencode($postId), [
                'status' => 'removed',
            ]);
            admin_json_response(['ok' => true]);

        case 'approve_post':
            $postId = (string) ($input['postId'] ?? '');
            if ($postId === '') {
                admin_json_response(['ok' => false, 'error' => 'missing_post_id'], 400);
            }
            firestore_patch_fields($secrets, 'posts/' . rawurlencode($postId), [
                'isUnderReview' => false,
                'flaggedByCopyright' => false,
            ]);
            firestore_patch_fields($secrets, 'admin_queue/' . rawurlencode($postId), [
                'status' => 'approved',
            ]);
            admin_json_response(['ok' => true]);

        case 'list_users':
            $users = firestore_list_collection($secrets, 'users', 100);
            usort($users, static function ($a, $b) {
                return strcmp((string) ($b['createdAt'] ?? ''), (string) ($a['createdAt'] ?? ''));
            });
            admin_json_response(['ok' => true, 'users' => $users]);

        case 'get_user':
            $uid = (string) ($input['uid'] ?? '');
            if ($uid === '') {
                admin_json_response(['ok' => false, 'error' => 'missing_uid'], 400);
            }
            $user = firestore_get_doc($secrets, 'users/' . rawurlencode($uid));
            admin_json_response(['ok' => true, 'user' => $user]);

        case 'update_user':
            $uid = (string) ($input['uid'] ?? '');
            $fields = $input['fields'] ?? null;
            if ($uid === '' || !is_array($fields) || $fields === []) {
                admin_json_response(['ok' => false, 'error' => 'invalid_payload'], 400);
            }
            $allowed = [
                'displayName', 'username', 'email', 'position', 'rank', 'rankPoints',
                'isSuspended', 'isAdmin', 'followersCount',
            ];
            $patch = [];
            foreach ($allowed as $key) {
                if (array_key_exists($key, $fields)) {
                    $patch[$key] = $fields[$key];
                }
            }
            if ($patch === []) {
                admin_json_response(['ok' => false, 'error' => 'no_allowed_fields'], 400);
            }
            firestore_patch_fields($secrets, 'users/' . rawurlencode($uid), $patch);
            admin_json_response(['ok' => true]);

        case 'suspend_user':
            $uid = (string) ($input['uid'] ?? '');
            if ($uid === '') {
                admin_json_response(['ok' => false, 'error' => 'missing_uid'], 400);
            }
            firestore_patch_fields($secrets, 'users/' . rawurlencode($uid), ['isSuspended' => true]);
            admin_json_response(['ok' => true]);

        case 'lift_suspension':
            $uid = (string) ($input['uid'] ?? '');
            if ($uid === '') {
                admin_json_response(['ok' => false, 'error' => 'missing_uid'], 400);
            }
            firestore_patch_fields($secrets, 'users/' . rawurlencode($uid), ['isSuspended' => false]);
            firestore_patch_fields($secrets, 'reported_accounts/' . rawurlencode($uid), [
                'status' => 'resolved',
            ]);
            admin_json_response(['ok' => true]);

        case 'list_queue':
            $items = firestore_list_collection($secrets, 'admin_queue', 100);
            $pending = array_values(array_filter($items, static function ($item) {
                return ($item['status'] ?? 'pending') === 'pending';
            }));
            admin_json_response(['ok' => true, 'items' => $pending]);

        default:
            admin_json_response(['ok' => false, 'error' => 'unknown_action'], 400);
    }
} catch (Throwable $e) {
    $message = $e->getMessage();
    $code = str_contains($message, 'not_configured') ? 503 : 500;
    admin_json_response(['ok' => false, 'error' => $message], $code);
}
