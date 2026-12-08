<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    header('Allow: GET, OPTIONS');
    echo json_encode(['error' => 'Method not allowed']);
    exit;
}

function resolve_car_image_url(?string $imageReference): ?string
{
    if ($imageReference === null || trim($imageReference) === '') {
        return null;
    }

    $imageReference = trim($imageReference);
    if (filter_var($imageReference, FILTER_VALIDATE_URL)) {
        return $imageReference;
    }

    if (
        basename($imageReference) !== $imageReference ||
        !preg_match('/\A[a-zA-Z0-9][a-zA-Z0-9 ._-]*\.(jpg|jpeg|png|webp)\z/i', $imageReference)
    ) {
        return null;
    }

    if (!is_file(__DIR__ . '/car_images/' . $imageReference)) {
        return null;
    }

    $scheme = !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off'
        ? 'https'
        : 'http';
    $host = $_SERVER['HTTP_HOST'] ?? 'localhost';
    $apiDirectory = rtrim(
        str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '/cars.php')),
        '/',
    );

    return $scheme . '://' . $host . $apiDirectory . '/car_images/' . rawurlencode($imageReference);
}

require_once __DIR__ . '/config.php';

try {
    $connection = database_connection();
    $statement = $connection->query(
        'SELECT id, name, category, seats, transmission, daily_rate, currency, image_url, pickup_location
         FROM cars
         WHERE is_available = 1
         ORDER BY created_at DESC, id DESC'
    );

    $cars = $statement->fetchAll();
    foreach ($cars as &$car) {
        $car['image_url'] = resolve_car_image_url($car['image_url']);
    }
    unset($car);

    echo json_encode(['data' => $cars], JSON_THROW_ON_ERROR);
} catch (Throwable $error) {
    error_log($error->getMessage());
    http_response_code(500);
    echo json_encode(['error' => 'Unable to load cars']);
}