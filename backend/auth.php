<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/auth_helpers.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

try {
    $connection = database_connection();

    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $user = authenticated_user($connection);
        if ($user === null) {
            api_respond(401, ['error' => 'Sign in to continue.']);
        }
        api_respond(200, ['data' => ['user' => $user]]);
    }

    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        header('Allow: GET, POST, OPTIONS');
        api_respond(405, ['error' => 'Method not allowed']);
    }

    $input = json_decode(file_get_contents('php://input'), true);
    if (!is_array($input)) {
        api_respond(400, ['error' => 'A JSON request body is required.']);
    }

    $action = $input['action'] ?? '';
    if ($action === 'logout') {
        $token = bearer_token();
        if ($token !== null) {
            $statement = $connection->prepare(
                'DELETE FROM user_sessions WHERE token_hash = :token_hash'
            );
            $statement->execute(['token_hash' => hash('sha256', $token)]);
        }
        api_respond(200, ['data' => ['signed_out' => true]]);
    }

    $usernameOrEmail = trim((string)($input['username_or_email'] ?? ''));
    $password = (string)($input['password'] ?? '');
    if ($action === 'register') {
        $username = trim((string)($input['username'] ?? ''));
        $email = trim((string)($input['email'] ?? ''));

        if (preg_match('/\A[a-zA-Z0-9_.-]{3,40}\z/', $username) !== 1) {
            api_respond(422, ['error' => 'Username must be 3-40 letters, numbers, dots, dashes, or underscores.']);
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 254) {
            api_respond(422, ['error' => 'Enter a valid email address.']);
        }
        if (strlen($password) < 8 || strlen($password) > 72) {
            api_respond(422, ['error' => 'Password must be 8-72 characters.']);
        }

        $connection->beginTransaction();
        try {
            $statement = $connection->prepare(
                'INSERT INTO users (username, email, password_hash)
                 VALUES (:username, :email, :password_hash)'
            );
            $statement->execute([
                'username' => $username,
                'email' => $email,
                'password_hash' => password_hash($password, PASSWORD_DEFAULT),
            ]);
            $userId = (int)$connection->lastInsertId();
            $token = create_user_session($connection, $userId);
            $connection->commit();
            api_respond(201, [
                'data' => [
                    'token' => $token,
                    'user' => ['id' => $userId, 'username' => $username, 'email' => $email],
                ],
            ]);
        } catch (PDOException $error) {
            if ($connection->inTransaction()) {
                $connection->rollBack();
            }
            if ($error->getCode() === '23000') {
                api_respond(409, ['error' => 'That username or email is already registered.']);
            }
            throw $error;
        }
    }

    if ($action === 'login') {
        if ($usernameOrEmail === '' || $password === '') {
            api_respond(422, ['error' => 'Enter your username or email and password.']);
        }

        $statement = $connection->prepare(
            'SELECT id, username, email, password_hash
             FROM users
             WHERE username = :username OR email = :email
             LIMIT 1'
        );
        $statement->execute([
            'username' => $usernameOrEmail,
            'email' => $usernameOrEmail,
        ]);
        $user = $statement->fetch();
        if ($user === false || !password_verify($password, $user['password_hash'])) {
            api_respond(401, ['error' => 'Invalid username/email or password.']);
        }

        $token = create_user_session($connection, (int)$user['id']);
        api_respond(200, [
            'data' => [
                'token' => $token,
                'user' => [
                    'id' => (int)$user['id'],
                    'username' => $user['username'],
                    'email' => $user['email'],
                ],
            ],
        ]);
    }

    api_respond(400, ['error' => 'Unknown authentication action.']);
} catch (Throwable $error) {
    if (isset($connection) && $connection->inTransaction()) {
        $connection->rollBack();
    }
    error_log($error->getMessage());
    api_respond(500, ['error' => 'Unable to process authentication request.']);
}