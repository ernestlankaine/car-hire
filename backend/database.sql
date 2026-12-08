CREATE DATABASE IF NOT EXISTS car_hire CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE car_hire;

CREATE TABLE IF NOT EXISTS cars (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    category VARCHAR(60) NOT NULL DEFAULT 'Sedan',
    seats TINYINT UNSIGNED NOT NULL DEFAULT 5,
    transmission ENUM('Automatic', 'Manual') NOT NULL DEFAULT 'Automatic',
    daily_rate DECIMAL(10, 2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'KES',
    image_url VARCHAR(500) DEFAULT NULL,
    pickup_location VARCHAR(120) NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

UPDATE cars
SET is_available = FALSE
WHERE image_url LIKE 'https://images.unsplash.com/%';

INSERT INTO cars
    (name, category, seats, transmission, daily_rate, currency, image_url, pickup_location)
SELECT 'BMW', 'Premium', 5, 'Automatic', 12000.00, 'KES', 'BMW.jpeg', 'Nairobi'
WHERE NOT EXISTS (SELECT 1 FROM cars WHERE image_url = 'BMW.jpeg');

INSERT INTO cars
    (name, category, seats, transmission, daily_rate, currency, image_url, pickup_location)
SELECT 'Toyota Land Cruiser Prado TX', 'SUV', 7, 'Automatic', 18000.00, 'KES', 'PRADO TX.jpeg', 'Nairobi'
WHERE NOT EXISTS (SELECT 1 FROM cars WHERE image_url = 'PRADO TX.jpeg');

INSERT INTO cars
    (name, category, seats, transmission, daily_rate, currency, image_url, pickup_location)
SELECT 'Range Rover Sport SVR', 'Luxury SUV', 5, 'Automatic', 35000.00, 'KES', 'Range Rover Sport SVR.jpeg', 'Nairobi'
WHERE NOT EXISTS (SELECT 1 FROM cars WHERE image_url = 'Range Rover Sport SVR.jpeg');

INSERT INTO cars
    (name, category, seats, transmission, daily_rate, currency, image_url, pickup_location)
SELECT 'Toyota RAV4', 'SUV', 5, 'Automatic', 10000.00, 'KES', 'RAV4.jpeg', 'Nairobi'
WHERE NOT EXISTS (SELECT 1 FROM cars WHERE image_url = 'RAV4.jpeg');

INSERT INTO cars
    (name, category, seats, transmission, daily_rate, currency, image_url, pickup_location)
SELECT 'Toyota Hilux', 'Pickup', 5, 'Automatic', 15000.00, 'KES', 'Toyota Hilux.jpeg', 'Nairobi'
WHERE NOT EXISTS (SELECT 1 FROM cars WHERE image_url = 'Toyota Hilux.jpeg');

CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(40) NOT NULL,
    email VARCHAR(254) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS user_sessions (
    token_hash CHAR(64) NOT NULL PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_user_sessions_expiry (expires_at),
    CONSTRAINT fk_user_sessions_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS bookings (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(24) NOT NULL UNIQUE,
    user_id BIGINT UNSIGNED NOT NULL,
    car_id BIGINT UNSIGNED NOT NULL,
    customer_name VARCHAR(120) NOT NULL,
    customer_email VARCHAR(254) NOT NULL,
    pickup_date DATE NOT NULL,
    return_date DATE NOT NULL,
    daily_rate DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'KES',
    status ENUM('pending', 'confirmed', 'cancelled') NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_bookings_car_dates (car_id, status, pickup_date, return_date),
    KEY idx_bookings_user_created (user_id, created_at),
    CONSTRAINT fk_bookings_car
        FOREIGN KEY (car_id) REFERENCES cars(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_bookings_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;