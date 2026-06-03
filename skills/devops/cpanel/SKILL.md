# SKILL: cPanel & Shared Hosting Deployment
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** DevOps

---

## Overview

Deploy Node.js and PHP apps to cPanel shared hosting without root access, Docker, or SSH tunnels. Every pattern here works on Hostinger, GoDaddy, NameCheap, and any WHM/cPanel host.

---

## PATTERNS

### Node.js on cPanel — Setup Node.js App
```bash
# cPanel → "Setup Node.js App" UI steps:
# 1. Node.js version: 20.x (LTS)
# 2. Application mode: Production
# 3. Application root: finggu-app   (folder inside /home/username/)
# 4. Application URL: yourdomain.com or subdomain
# 5. Application startup file: server.js

# Your server.js MUST listen on the port cPanel assigns:
# process.env.PORT is set automatically by cPanel
```

```javascript
// server.js — cPanel-compatible entry point
// finggu convention: always use process.env.PORT for cPanel
const FINGGU_PORT = process.env.PORT || 3000;

app.listen(FINGGU_PORT, '127.0.0.1', () => {
  console.log(`[Finggu] Server running on port ${FINGGU_PORT}`);
});
```

### Environment Variables on cPanel (no .env in public_html)
```bash
# Method 1: cPanel → "Setup Node.js App" → Environment Variables UI
# Add each key/value there — safest method

# Method 2: Store .env one level above public_html
# File: /home/username/.env  (NOT /home/username/public_html/.env)

# Load it in your app:
import { config } from 'dotenv';
import { join } from 'path';
config({ path: join(process.env.HOME, '.env') });

# Method 3: .htaccess for PHP
# SetEnv DB_HOST localhost
# SetEnv DB_NAME mydb
```

### PHP .env Loading (no Composer needed)
```php
<?php
// config/fingguEnv.php — load .env without any library
function fingguFn_loadEnv(string $path): void {
    if (!file_exists($path)) return;
    
    $FINGGU_lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    foreach ($FINGGU_lines as $FINGGU_line) {
        if (str_starts_with(trim($FINGGU_line), '#')) continue;
        if (!str_contains($FINGGU_line, '=')) continue;
        
        [$FINGGU_key, $FINGGU_value] = explode('=', $FINGGU_line, 2);
        $FINGGU_key   = trim($FINGGU_key);
        $FINGGU_value = trim($FINGGU_value, " \t\n\r\0\x0B\"'");
        
        if (!array_key_exists($FINGGU_key, $_SERVER) && !array_key_exists($FINGGU_key, $_ENV)) {
            putenv("{$FINGGU_key}={$FINGGU_value}");
            $_ENV[$FINGGU_key]    = $FINGGU_value;
            $_SERVER[$FINGGU_key] = $FINGGU_value;
        }
    }
}

// Load from above public_html
fingguFn_loadEnv(dirname($_SERVER['DOCUMENT_ROOT']) . '/.env');
```

### Deploying via GitHub Actions FTP
```yaml
# .github/workflows/finggu-cpanel-deploy.yml
name: Deploy to cPanel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with: { node-version: '20', cache: 'npm' }

      - name: Install & Build
        run: |
          npm ci --omit=dev
          npm run build

      # Exclude files that shouldn't go to server
      - name: Deploy via FTP
        uses: SamKirkland/FTP-Deploy-Action@v4.3.4
        with:
          server: ${{ secrets.CPANEL_FTP_HOST }}
          username: ${{ secrets.CPANEL_FTP_USER }}
          password: ${{ secrets.CPANEL_FTP_PASS }}
          local-dir: ./
          server-dir: /finggu-app/
          exclude: |
            **/.git*/**
            **/node_modules/**
            **/.env*
            **/tests/**
            **/*.test.*
            **/coverage/**
            **/.github/**

      # Restart Node.js app after deploy via cPanel API
      - name: Restart Node App
        run: |
          curl -s -X POST "https://${{ secrets.CPANEL_HOST }}:2083/execute/NodeJS/restart_app" \
            -H "Authorization: cpanel ${{ secrets.CPANEL_USER }}:${{ secrets.CPANEL_TOKEN }}" \
            -d "app_name=finggu-app"
```

### MySQL on Shared Hosting
```javascript
// config/fingguDb.js — cPanel MySQL always uses localhost
const FINGGU_DB_CONFIG = {
  host: 'localhost',       // ALWAYS localhost on shared hosting
  port: 3306,
  user: process.env.DB_USER,     // format: cpanelusername_dbuser
  password: process.env.DB_PASS,
  database: process.env.DB_NAME, // format: cpanelusername_dbname
  waitForConnections: true,
  connectionLimit: 5,     // shared hosting: keep low (5-10 max)
  connectTimeout: 10000
};
```

### Cron Jobs on cPanel
```bash
# cPanel → Cron Jobs → Add New Cron Job
# Always use full paths — cPanel crons have no PATH context

# Run PHP script every hour
0 * * * * /usr/local/bin/php /home/username/finggu-app/cron/fingguHourlyJob.php >> /home/username/logs/finggu-cron.log 2>&1

# Run Node.js script daily at 2 AM
0 2 * * * /usr/local/bin/node /home/username/finggu-app/cron/fingguDailySync.js >> /home/username/logs/finggu-cron.log 2>&1

# Check what PHP/Node paths are available:
# cPanel → Terminal → which php  &&  which node
```

### SSL & HTTPS Redirect
```apache
# .htaccess — force HTTPS always
RewriteEngine On
RewriteCond %{HTTPS} off
RewriteRule ^(.*)$ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]

# www to non-www (or reverse)
RewriteCond %{HTTP_HOST} ^www\.(.+)$ [NC]
RewriteRule ^ https://%1%{REQUEST_URI} [R=301,L]
```

### PHP Version & Config via .htaccess
```apache
# .htaccess — PHP settings for shared hosting
php_value upload_max_filesize 32M
php_value post_max_size 32M
php_value max_execution_time 120
php_value memory_limit 256M
php_value session.cookie_httponly 1
php_value session.cookie_secure 1
php_flag display_errors Off
php_value error_log /home/username/logs/php_errors.log
```

### Subdomain Setup for APIs
```
# DNS / cPanel subdomains approach:
# api.yourdomain.com → /home/username/api/
# admin.yourdomain.com → /home/username/admin-panel/
# Each subdomain gets its own document root
# Each can have its own .htaccess and PHP/Node app

# For Node.js API on subdomain:
# cPanel → Subdomains → Create subdomain → api
# cPanel → Setup Node.js App → Application URL → api.yourdomain.com
```

---

## ANTI-PATTERNS

- ❌ Putting `.env` inside `public_html` — publicly accessible
- ❌ Using `127.0.0.1` for MySQL on shared hosting — use `localhost`
- ❌ High connection pool size on shared hosting — max 5-10
- ❌ Running `npm install` on server in production — always `npm ci --omit=dev`
- ❌ Uploading `node_modules` via FTP — huge and slow; install on server via cPanel UI
- ❌ No error logging — always redirect stderr to a log file
- ❌ Forgetting to restart Node.js app after deploy — changes won't apply
- ❌ Using relative paths in cron jobs — always use absolute paths

---

## CONVENTIONS

- App folder names: `finggu-<appname>` (e.g. `finggu-cms`, `finggu-api`)
- Log files: `/home/username/logs/finggu-<appname>.log`
- .env location: `/home/username/.env` — never inside `public_html`
- DB naming: `cpanelusername_finggu_<dbname>` (cPanel format)
- Always test cron commands manually in terminal before scheduling
