# ENRO-PRISM API

Laravel REST API foundation for the Flutter client.

## MySQL configuration

Set these values in `.env` before running migrations:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=enro_prism
DB_USERNAME=root
DB_PASSWORD=
```

Install Laravel dependencies and Sanctum, then migrate:

```powershell
composer install
composer require laravel/sanctum
php artisan migrate
php artisan serve
```

## Implemented API contract

- `POST /api/login` accepts the shared prototype credentials `ENRO` / `00` and returns a token.
- `POST /api/logout` revokes the current token.
- `GET /api/records?search=&status=` returns paginated PPMP/PR records.
- `POST /api/records` creates a PPMP or PR record.
- `GET /api/records/{record}` returns a record with department, handler, and audit history.
- `PUT|PATCH /api/records/{record}` updates its status and handler and saves an audit log.

The API routes require Laravel Sanctum. Roles stored on users are `administrator`, `staff`, `department_head`, `processor`, and `viewer`; production deployment should add route policies to enforce each role's scope.
