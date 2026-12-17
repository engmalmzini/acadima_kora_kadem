<?php

declare(strict_types=1);

require __DIR__ . '/admin_bootstrap.php';

$config = admin_read_app_config();
admin_json_response([
    'ok' => true,
    'adsEnabled' => $config['adsEnabled'],
    'updatedAt' => $config['updatedAt'],
]);
