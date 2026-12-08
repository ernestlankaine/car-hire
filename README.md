# Car Hire App

## Local API setup

1. Start Apache and MySQL in XAMPP.
2. Copy the `backend` folder into `C:\xampp\htdocs\car_hire_api`.
3. In phpMyAdmin, import `C:\xampp\htdocs\car_hire_api\database.sql`.
4. If your MySQL credentials differ from the XAMPP defaults, update `backend/config.php`.
5. Check the API at `http://localhost/car_hire_api/cars.php`.

For an existing `car_hire` database, import `backend/migrations/001_user_accounts.sql`
once in phpMyAdmin. Fresh installations get the account and trip tables from
`database.sql`.

## Accounts and hire requests

Customers register and sign in through the PHP API. Passwords are stored as
server-side hashes; signed-in sessions expire after 30 days. New hire requests
are saved as pending and appear in **My trips** for the signed-in customer only.
Pending requests do not reserve a car's dates; only confirmed bookings block
overlapping requests. No payment is processed yet. Keep local development on
localhost; use HTTPS and secure token storage before deploying publicly.

## Car photos

Put each car photo in `C:\xampp\htdocs\car_hire_api\car_images` using a simple
filename such as `lexus.jpg`. In the `cars.image_url` database column, store only
that filename. The API resolves it to the local photo URL; supported formats are
JPG, JPEG, PNG, and WebP. The photo must be in the folder before the car is shown.

Example SQL for adding a car with its local photo:

```sql
INSERT INTO cars
	(name, category, seats, transmission, daily_rate, currency, image_url, pickup_location)
VALUES
	('Lexus ES', 'Premium', 5, 'Automatic', 12500.00, 'KES', 'lexus.jpg', 'Nairobi CBD');
```

Existing rows with full HTTPS image URLs continue to work while you move photos
to local storage. A missing local photo is returned as `null`, so the app shows
its built-in car placeholder instead of a broken image.

The Android emulator uses `http://10.0.2.2/car_hire_api` by default. For a physical
device, pass your computer's LAN URL when starting Flutter, for example:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.20/car_hire_api
```

Replace the example IP with your computer's address. The app currently uses plain
HTTP for local development; use HTTPS and remove Android's cleartext allowance
before deploying beyond a local test environment.

## Flutter

```powershell
flutter pub get
flutter run
```
