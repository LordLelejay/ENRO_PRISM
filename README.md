# ENRO-PRISM

A Flutter prototype for internal PPMP and Purchase Request monitoring. It targets Android and Windows desktop from one Dart codebase.

## Prototype coverage

- Shared ENRO authentication (`ENRO` / `00`) without role-based logins
- Dashboard monitoring for active, attention-needed, and completed requests
- PPMP and Purchase Request listing with search and status filters
- Record creation, status/handler update, and processing history
- Responsive navigation rail for desktop and bottom navigation for mobile
- Laravel API contract, migration, models, controllers, and routes in `backend/`

## Run the Flutter client

Install the Flutter SDK, then generate the native Android and Windows host projects once:

```powershell
./setup_flutter.ps1
flutter run -d windows
```

For Android, start an emulator or connect a device and run `flutter run`.

The client currently starts with in-memory demo data (`MockProcurementRepository`). Replace it with `ApiProcurementRepository` once the Laravel API is configured.

## API setup

Configure MySQL in `backend/.env`, install dependencies, then run migrations. Laravel Sanctum provides the token endpoints used by the Flutter client:

```powershell
cd backend
composer require laravel/sanctum
php artisan migrate
php artisan serve
```
