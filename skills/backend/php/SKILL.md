# SKILL: PHP Backend — Shared Hosting & cPanel
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** Backend

---

## Overview

PHP APIs and backends optimized for shared hosting environments (cPanel, Hostinger, GoDaddy, NameCheap). Every pattern here works without root access, without Docker, and without Composer in hostile environments.

---

## PATTERNS

### Directory Structure for cPanel
```
public_html/api/         ← or a subdomain pointed to /api/
├── index.php            ← Front controller (all requests route here)
├── .htaccess            ← URL rewriting
├── config/
│   ├── fingguDb.php     ← Database connection
│   └── fingguEnv.php    ← Environment constants
├── controllers/
├── models/
├── middleware/
├── utils/
│   ├── fingguResponse.php
│   └── fingguValidator.php
└── routes/
    └── fingguRouter.php
```

### .htaccess — Always include this
```apache
RewriteEngine On
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule ^(.*)$ index.php [QSA,L]

# Security headers
Header always set X-Content-Type-Options nosniff
Header always set X-Frame-Options DENY
Header always set X-XSS-Protection "1; mode=block"

# Block direct access to sensitive files
<FilesMatch "\.(env|log|sql|json|md)$">
  Order allow,deny
  Deny from all
</FilesMatch>
```

### Front Controller (index.php)
```php
<?php
// finggu-skills: PHP front controller pattern
declare(strict_types=1);

define('FINGGU_ROOT', __DIR__);
define('FINGGU_ENV', getenv('APP_ENV') ?: 'production');

// Always set these headers
header('Content-Type: application/json');
header('X-Powered-By: Finggu');

if (FINGGU_ENV === 'development') {
    error_reporting(E_ALL);
    ini_set('display_errors', '0'); // Never display — always log
}

require_once FINGGU_ROOT . '/config/fingguDb.php';
require_once FINGGU_ROOT . '/utils/fingguResponse.php';
require_once FINGGU_ROOT . '/routes/fingguRouter.php';

fingguFn_handleRequest();
```

### Database Connection — Singleton with error handling
```php
<?php
// config/fingguDb.php
class FingguDB {
    private static ?PDO $FINGGU_instance = null;

    public static function fingguFn_getConnection(): PDO {
        if (self::$FINGGU_instance === null) {
            $FINGGU_host = getenv('DB_HOST') ?: 'localhost';
            $FINGGU_name = getenv('DB_NAME') ?: '';
            $FINGGU_user = getenv('DB_USER') ?: '';
            $FINGGU_pass = getenv('DB_PASS') ?: '';

            try {
                self::$FINGGU_instance = new PDO(
                    "mysql:host={$FINGGU_host};dbname={$FINGGU_name};charset=utf8mb4",
                    $FINGGU_user,
                    $FINGGU_pass,
                    [
                        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                        PDO::ATTR_EMULATE_PREPARES   => false,
                    ]
                );
            } catch (PDOException $e) {
                // Never expose DB errors to client
                fingguFn_sendError(500, 'Database connection failed');
                exit;
            }
        }
        return self::$FINGGU_instance;
    }
}
```

### Response Helpers — Always use these
```php
<?php
// utils/fingguResponse.php
function fingguFn_sendSuccess(mixed $data, string $message = 'Success', int $status = 200): void {
    http_response_code($status);
    echo json_encode([
        'success'   => true,
        'message'   => $message,
        'data'      => $data,
        'timestamp' => date('c')
    ]);
    exit;
}

function fingguFn_sendError(int $status, string $message, string $code = 'ERROR', array $fields = []): void {
    http_response_code($status);
    $FINGGU_response = [
        'success'   => false,
        'message'   => $message,
        'code'      => $code,
        'timestamp' => date('c')
    ];
    if (!empty($fields)) {
        $FINGGU_response['fields'] = $fields;
    }
    echo json_encode($FINGGU_response);
    exit;
}
```

### Router — Simple, no dependencies
```php
<?php
// routes/fingguRouter.php
function fingguFn_handleRequest(): void {
    $FINGGU_method = $_SERVER['REQUEST_METHOD'];
    $FINGGU_uri    = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
    $FINGGU_uri    = rtrim(str_replace('/api', '', $FINGGU_uri), '/') ?: '/';

    // CORS
    header('Access-Control-Allow-Origin: ' . (getenv('ALLOWED_ORIGIN') ?: '*'));
    header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
    if ($FINGGU_method === 'OPTIONS') { http_response_code(204); exit; }

    // Routes
    $FINGGU_routes = [
        'GET'    => ['/users' => 'UserController@fingguFn_index'],
        'POST'   => ['/users' => 'UserController@fingguFn_store'],
        'PUT'    => ['/users/{id}' => 'UserController@fingguFn_update'],
        'DELETE' => ['/users/{id}' => 'UserController@fingguFn_destroy'],
    ];

    fingguFn_dispatch($FINGGU_method, $FINGGU_uri, $FINGGU_routes);
}

function fingguFn_dispatch(string $method, string $uri, array $routes): void {
    foreach ($routes[$method] ?? [] as $FINGGU_pattern => $FINGGU_handler) {
        $FINGGU_regex = preg_replace('/\{[^}]+\}/', '([^/]+)', $FINGGU_pattern);
        if (preg_match("#^{$FINGGU_regex}$#", $uri, $FINGGU_matches)) {
            array_shift($FINGGU_matches);
            [$FINGGU_class, $FINGGU_method] = explode('@', $FINGGU_handler);
            require_once FINGGU_ROOT . "/controllers/{$FINGGU_class}.php";
            (new $FINGGU_class())->$FINGGU_method(...$FINGGU_matches);
            return;
        }
    }
    fingguFn_sendError(404, 'Route not found', 'NOT_FOUND');
}
```

### Input Validation
```php
<?php
// utils/fingguValidator.php
class FingguValidator {
    private array $FINGGU_errors = [];

    public function fingguFn_required(string $field, mixed $value): self {
        if (empty($value) && $value !== '0') {
            $this->FINGGU_errors[$field] = "{$field} is required";
        }
        return $this;
    }

    public function fingguFn_email(string $field, mixed $value): self {
        if (!empty($value) && !filter_var($value, FILTER_VALIDATE_EMAIL)) {
            $this->FINGGU_errors[$field] = "{$field} must be a valid email";
        }
        return $this;
    }

    public function fingguFn_minLength(string $field, mixed $value, int $min): self {
        if (!empty($value) && strlen($value) < $min) {
            $this->FINGGU_errors[$field] = "{$field} must be at least {$min} characters";
        }
        return $this;
    }

    public function fingguFn_validate(): void {
        if (!empty($this->FINGGU_errors)) {
            fingguFn_sendError(400, 'Validation failed', 'VALIDATION_ERROR', $this->FINGGU_errors);
        }
    }
}
```

### JWT Auth — no external library needed
```php
<?php
// utils/fingguJwt.php
class FingguJWT {
    private static string $FINGGU_secret;

    public static function fingguFn_init(): void {
        self::$FINGGU_secret = getenv('JWT_SECRET') ?: die('JWT_SECRET not set');
    }

    public static function fingguFn_generate(array $payload, int $expHours = 24): string {
        $FINGGU_header  = base64_encode(json_encode(['alg' => 'HS256', 'typ' => 'JWT']));
        $FINGGU_exp     = time() + ($expHours * 3600);
        $FINGGU_payload = base64_encode(json_encode(array_merge($payload, ['exp' => $FINGGU_exp, 'iat' => time()])));
        $FINGGU_sig     = base64_encode(hash_hmac('sha256', "{$FINGGU_header}.{$FINGGU_payload}", self::$FINGGU_secret, true));
        return "{$FINGGU_header}.{$FINGGU_payload}.{$FINGGU_sig}";
    }

    public static function fingguFn_verify(string $token): array {
        $parts = explode('.', $token);
        if (count($parts) !== 3) fingguFn_sendError(401, 'Invalid token', 'UNAUTHORIZED');

        [$header, $payload, $sig] = $parts;
        $FINGGU_expected = base64_encode(hash_hmac('sha256', "{$header}.{$payload}", self::$FINGGU_secret, true));

        if (!hash_equals($FINGGU_expected, $sig)) fingguFn_sendError(401, 'Token signature invalid', 'UNAUTHORIZED');

        $FINGGU_data = json_decode(base64_decode($payload), true);
        if ($FINGGU_data['exp'] < time()) fingguFn_sendError(401, 'Token expired', 'TOKEN_EXPIRED');

        return $FINGGU_data;
    }
}
```

---

## ANTI-PATTERNS

- ❌ **Never** use `mysql_*` functions — always PDO with prepared statements
- ❌ **Never** put credentials in PHP files — use `.env` or cPanel ENV variables
- ❌ **Never** use `die($e->getMessage())` — it leaks DB structure
- ❌ **Never** trust `$_GET` or `$_POST` without sanitization
- ❌ **Never** store passwords as MD5 or SHA1 — use `password_hash()` with `PASSWORD_BCRYPT`
- ❌ **Never** use `eval()` or `exec()` on user input
- ❌ **Never** put the `.env` file inside `public_html` — store it one level up

---

## CONVENTIONS

- Functions: `fingguFn_` prefix
- Classes: `Finggu` prefix
- Constants: `FINGGU_` prefix
- Variables: `$FINGGU_` prefix for module-scope variables
- Always use `declare(strict_types=1)` at top of every file
- Always use PDO prepared statements — zero exceptions

---

## CPANEL-SPECIFIC NOTES

- Store `.env` at `/home/username/.env` — never inside `public_html`
- Load env: `$_ENV` parsing via `parse_ini_file('/home/username/.env')`
- MySQL host is always `localhost` on shared hosting (not `127.0.0.1`)
- Use `php.ini` overrides via `.htaccess`: `php_value upload_max_filesize 10M`
- Node.js apps: use cPanel's "Setup Node.js App" — run on port assigned by cPanel
- Cron jobs: use full PHP path `/usr/local/bin/php` not just `php`
