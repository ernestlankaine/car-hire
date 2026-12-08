<?php
declare(strict_types=1);

function api_respond(int $status, array $payload): void
{
    http_response_code($status);
    echo json_encode($payload);
    exit;
}

function bearer_token(): ?string
{
    $header = $_SERVER['HTTP_AUTHORIZATION']
        ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION']
        ?? '';

    if ($header === '' && function_exists('getallheaders')) {
        foreach (getallheaders() as $name => $value) {
            if (strtolower($name) === 'authorization') {
                $header = $value;
                break;
            }
        }
    }

    if (preg_match('/\ABearer\s+([A-Za-z0-9_-]+)\z/i', $header, $matches) !== 1) {
        return null;
    }

    return $matches[1];
}

function create_user_session(PDO $connection, int $userId): string
{
    $connection->exec('DELETE FROM user_sessions WHERE expires_at <= UTC_TIMESTAMP()');
    $token = rtrim(strtr(base64_encode(random_bytes(32)), '+/', '-_'), '=');
    $statement = $connection->prepare(
        'INSERT INTO user_sessions (token_hash, user_id, expires_at)
         VALUES (:token_hash, :user_id, DATE_ADD(UTC_TIMESTAMP(), INTERVAL 30 DAY))'
    );
    $statement->execute([
        'token_hash' => hash('sha256', $token),
        'user_id' => $userId,
    ]);

    return $token;
}

function authenticated_user(PDO $connection): ?array
{
    $token = bearer_token();
    if ($token === null) {
        return null;
    }

    $statement = $connection->prepare(
        'SELECT users.id, users.username, users.email
         FROM user_sessions
         INNER JOIN users ON users.id = user_sessions.user_id
         WHERE user_sessions.token_hash = :token_hash
           AND user_sessions.expires_at > UTC_TIMESTAMP()
         LIMIT 1'
    );
    $statement->execute(['token_hash' => hash('sha256', $token)]);
    $user = $statement->fetch();

    return $user ?: null;
}