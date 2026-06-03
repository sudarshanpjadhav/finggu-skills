# SKILL: MySQL — Schema Design, Indexing & Optimization
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** Database

---

## Overview

Design MySQL schemas that scale, write queries that perform, and maintain databases that don't become technical debt. Every pattern here is battle-tested in production.

---

## PATTERNS

### Schema Design Conventions
```sql
-- finggu convention: every table follows this baseline
CREATE TABLE finggu_users (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ulid          CHAR(26)        NOT NULL,                  -- public-facing ID
  email         VARCHAR(255)    NOT NULL,
  name          VARCHAR(100)    NOT NULL,
  status        ENUM('active','inactive','banned') NOT NULL DEFAULT 'active',
  role          ENUM('user','admin','moderator')   NOT NULL DEFAULT 'user',
  metadata      JSON            DEFAULT NULL,              -- flexible extra data
  created_at    DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at    DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at    DATETIME(3)     DEFAULT NULL,              -- soft delete

  PRIMARY KEY (id),
  UNIQUE KEY uq_finggu_users_ulid  (ulid),
  UNIQUE KEY uq_finggu_users_email (email),
  KEY idx_finggu_users_status      (status),
  KEY idx_finggu_users_deleted     (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### Naming Rules
```
Tables:    finggu_<noun_plural>         (finggu_users, finggu_products, finggu_orders)
Columns:   snake_case                   (first_name, created_at, is_active)
PKs:       id (BIGINT UNSIGNED AUTO_INCREMENT)
Public IDs: ulid CHAR(26) — never expose integer IDs in URLs
Indexes:   idx_<table>_<column(s)>     (idx_finggu_users_email)
Unique:    uq_<table>_<column(s)>      (uq_finggu_users_email)
FKs:       fk_<table>_<ref_table>      (fk_finggu_orders_user)
```

### Soft Deletes — always use for user-facing data
```sql
-- Never hard-delete user-generated content
-- Add deleted_at to every important table
-- Query pattern:
SELECT * FROM finggu_users WHERE deleted_at IS NULL;
-- Delete pattern:
UPDATE finggu_users SET deleted_at = NOW(3) WHERE id = ?;
```

### Indexing Strategy
```sql
-- 1. Always index foreign keys
ALTER TABLE finggu_orders ADD KEY idx_finggu_orders_user_id (user_id);

-- 2. Composite index: most selective column first
-- For: WHERE status = 'active' AND created_at > '2026-01-01'
ALTER TABLE finggu_orders ADD KEY idx_finggu_orders_status_created (status, created_at);

-- 3. Covering index: include all columns needed by query
-- For: SELECT id, name, email FROM finggu_users WHERE status = 'active'
ALTER TABLE finggu_users ADD KEY idx_finggu_users_status_cover (status, id, name, email);

-- 4. Full-text search
ALTER TABLE finggu_products ADD FULLTEXT KEY ft_finggu_products_search (name, description);
-- Query: WHERE MATCH(name, description) AGAINST(? IN BOOLEAN MODE)

-- EXPLAIN every slow query:
EXPLAIN SELECT * FROM finggu_orders WHERE user_id = 1 AND status = 'pending';
```

### Query Patterns — safe and optimized
```sql
-- Pagination (offset — simple)
SELECT id, name, email, created_at
FROM finggu_users
WHERE deleted_at IS NULL
ORDER BY created_at DESC
LIMIT 20 OFFSET 0;   -- OFFSET = (page - 1) * limit

-- Pagination (cursor — better for large tables)
SELECT id, name, created_at
FROM finggu_users
WHERE deleted_at IS NULL
  AND id < ?  -- cursor value from last page
ORDER BY id DESC
LIMIT 20;

-- Upsert (insert or update)
INSERT INTO finggu_user_settings (user_id, `key`, `value`, updated_at)
VALUES (?, ?, ?, NOW(3))
ON DUPLICATE KEY UPDATE `value` = VALUES(`value`), updated_at = NOW(3);

-- Bulk insert (always batch, never loop)
INSERT INTO finggu_events (user_id, type, data, created_at) VALUES
  (1, 'login', '{}', NOW()),
  (2, 'purchase', '{"amount":500}', NOW()),
  (3, 'signup', '{}', NOW());
-- Max 1000 rows per INSERT

-- JSON column queries
SELECT * FROM finggu_users
WHERE JSON_EXTRACT(metadata, '$.plan') = 'pro';
-- Or with generated column for indexed JSON:
ALTER TABLE finggu_users
  ADD COLUMN plan VARCHAR(50) GENERATED ALWAYS AS (JSON_UNQUOTE(JSON_EXTRACT(metadata, '$.plan'))) STORED,
  ADD KEY idx_finggu_users_plan (plan);
```

### Transactions — always for multi-step operations
```javascript
// fingguFn_runTransaction — Node.js pattern
const fingguFn_runTransaction = async (db, fingguFn_callback) => {
  const conn = await db.getConnection();
  await conn.beginTransaction();
  try {
    const result = await fingguFn_callback(conn);
    await conn.commit();
    return result;
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }
};

// Usage:
await fingguFn_runTransaction(pool, async (conn) => {
  await conn.query('UPDATE finggu_accounts SET balance = balance - ? WHERE id = ?', [amount, fromId]);
  await conn.query('UPDATE finggu_accounts SET balance = balance + ? WHERE id = ?', [amount, toId]);
  await conn.query('INSERT INTO finggu_transactions (from_id, to_id, amount) VALUES (?,?,?)', [fromId, toId, amount]);
});
```

### Migration Pattern
```sql
-- migrations/001_finggu_create_users.sql
-- Up
CREATE TABLE finggu_users ( ... );

-- migrations/002_finggu_add_users_phone.sql
-- Up
ALTER TABLE finggu_users ADD COLUMN phone VARCHAR(20) DEFAULT NULL AFTER email;
ALTER TABLE finggu_users ADD KEY idx_finggu_users_phone (phone);

-- Down (always write rollback)
ALTER TABLE finggu_users DROP COLUMN phone;
```

---

## ANTI-PATTERNS

- ❌ `SELECT *` in production — list columns explicitly
- ❌ String concatenation in SQL — always parameterized queries
- ❌ No indexes on foreign keys — causes full table scans
- ❌ Storing comma-separated values in a column — use junction table
- ❌ `INT` for IDs on high-traffic tables — use `BIGINT UNSIGNED`
- ❌ `TEXT` for short strings — use `VARCHAR`
- ❌ Missing `utf8mb4` charset — causes emoji storage failures
- ❌ `DATETIME` without precision — use `DATETIME(3)` for milliseconds
- ❌ Hard deletes on user data — use `deleted_at` soft delete
- ❌ N+1 queries in loops — always JOIN or bulk query

---

## CONVENTIONS

- Table prefix: `finggu_` on all tables
- Always `ENGINE=InnoDB`, `CHARSET=utf8mb4`, `COLLATE=utf8mb4_unicode_ci`
- `created_at` and `updated_at` on every table
- Public-facing ID: `ulid` CHAR(26) — never expose `id` integer in API responses
- Money/currency: `DECIMAL(15,2)` — never FLOAT for financial data
