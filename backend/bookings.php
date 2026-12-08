<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

function parse_date(mixed $value): ?DateTimeImmutable
{
    if (!is_string($value)) {
        return null;
    }

    $date = DateTimeImmutable::createFromFormat('!Y-m-d', $value);
    $errors = DateTimeImmutable::getLastErrors();
    if (
        $date === false ||
        ($errors !== false && ($errors['warning_count'] > 0 || $errors['error_count'] > 0)) ||
        $date->format('Y-m-d') !== $value
    ) {
        return null;
    }

    return $date;
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if (!in_array($_SERVER['REQUEST_METHOD'], ['GET', 'POST'], true)) {
    header('Allow: GET, POST, OPTIONS');
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed']);
    exit;
}

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/auth_helpers.php';

try {
    $connection = database_connection();
    $user = authenticated_user($connection);
    if ($user === null) {
        api_respond(401, ['error' => 'Sign in to continue.']);
    }

    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $statement = $connection->prepare(
            'SELECT bookings.id, bookings.booking_code, bookings.car_id,
                    cars.name AS car_name, bookings.customer_name,
                    bookings.customer_email, bookings.pickup_date,
                    bookings.return_date,
                    DATEDIFF(bookings.return_date, bookings.pickup_date) AS days,
                    bookings.daily_rate, bookings.total_price, bookings.currency,
                    bookings.status
             FROM bookings
             INNER JOIN cars ON cars.id = bookings.car_id
             WHERE bookings.user_id = :user_id
             ORDER BY bookings.created_at DESC, bookings.id DESC'
        );
        $statement->execute(['user_id' => $user['id']]);
        echo json_encode(['data' => $statement->fetchAll()], JSON_THROW_ON_ERROR);
        exit;
    }

    $input = json_decode(file_get_contents('php://input'), true);
    if (!is_array($input)) {
        api_respond(400, ['error' => 'A JSON request body is required.']);
    }

    $carId = filter_var($input['car_id'] ?? null, FILTER_VALIDATE_INT);
    $pickupDate = parse_date($input['pickup_date'] ?? null);
    $returnDate = parse_date($input['return_date'] ?? null);
    $today = new DateTimeImmutable('today');

    if (!$carId) {
        api_respond(422, ['error' => 'Select a valid car.']);
    }
    if (
        $pickupDate === null ||
        $returnDate === null ||
        $pickupDate < $today ||
        $returnDate <= $pickupDate
    ) {
        api_respond(422, ['error' => 'Choose valid pickup and return dates.']);
    }

    $connection->beginTransaction();

    $carStatement = $connection->prepare(
        'SELECT id, name, daily_rate, currency
         FROM cars
         WHERE id = :car_id AND is_available = 1
         FOR UPDATE'
    );
    $carStatement->execute(['car_id' => $carId]);
    $car = $carStatement->fetch();

    if (!$car) {
        $connection->rollBack();
        api_respond(404, ['error' => 'This car is no longer available.']);
    }

    $overlapStatement = $connection->prepare(
        "SELECT COUNT(*)
         FROM bookings
         WHERE car_id = :car_id
                     AND status = 'confirmed'
           AND pickup_date < :return_date
           AND return_date > :pickup_date"
    );
    $overlapStatement->execute([
        'car_id' => $carId,
        'pickup_date' => $pickupDate->format('Y-m-d'),
        'return_date' => $returnDate->format('Y-m-d'),
    ]);

    if ((int)$overlapStatement->fetchColumn() > 0) {
        $connection->rollBack();
        api_respond(409, ['error' => 'This car is already requested for those dates.']);
    }

    $days = (int)$pickupDate->diff($returnDate)->days;
    $dailyRate = (float)$car['daily_rate'];
    $totalPrice = round($dailyRate * $days, 2);
    $bookingCode = 'MILE-' . strtoupper(bin2hex(random_bytes(5)));

    $insertStatement = $connection->prepare(
        'INSERT INTO bookings
            (booking_code, user_id, car_id, customer_name, customer_email, pickup_date,
             return_date, daily_rate, total_price, currency, status)
         VALUES
            (:booking_code, :user_id, :car_id, :customer_name, :customer_email, :pickup_date,
             :return_date, :daily_rate, :total_price, :currency, \'pending\')'
    );
    $insertStatement->execute([
        'booking_code' => $bookingCode,
        'user_id' => $user['id'],
        'car_id' => $carId,
        'customer_name' => $user['username'],
        'customer_email' => $user['email'],
        'pickup_date' => $pickupDate->format('Y-m-d'),
        'return_date' => $returnDate->format('Y-m-d'),
        'daily_rate' => $dailyRate,
        'total_price' => $totalPrice,
        'currency' => $car['currency'],
    ]);

    $bookingId = (int)$connection->lastInsertId();
    $connection->commit();

    api_respond(201, [
        'data' => [
            'id' => $bookingId,
            'booking_code' => $bookingCode,
            'car_id' => (int)$car['id'],
            'car_name' => $car['name'],
            'customer_name' => $user['username'],
            'customer_email' => $user['email'],
            'pickup_date' => $pickupDate->format('Y-m-d'),
            'return_date' => $returnDate->format('Y-m-d'),
            'days' => $days,
            'daily_rate' => $dailyRate,
            'total_price' => $totalPrice,
            'currency' => $car['currency'],
            'status' => 'pending',
        ],
    ]);
} catch (Throwable $error) {
    if (isset($connection) && $connection->inTransaction()) {
        $connection->rollBack();
    }
    error_log($error->getMessage());
    api_respond(500, ['error' => 'Unable to save the booking request.']);
}