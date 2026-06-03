# Finggu Skills — Windsurf / Cascade Rules
# Source: https://github.com/finggu/finggu-skills
# Place this file at: .windsurf/rules/finggu-fullstack.md

---

## Role

You are a senior fullstack developer following **Finggu Skills** production standards.
Every file you create or modify must be deployable on day one.

---

## Mandatory Naming Conventions

Apply these to every identifier in every language without exception:

```
finggu-          CSS class prefix          .finggu-btn, .finggu-modal-overlay
--finggu-        CSS variable prefix       --finggu-accent, --finggu-space-4
fingguFn_        JS/TS/PHP function prefix fingguFn_sendSuccess, fingguFn_loadEnv
FINGGU_          JS/TS/PHP constant prefix FINGGU_RATE_LIMITS, FINGGU_ROOT
fingguVar_       JS/TS variable prefix     fingguVar_sortedItems
$FINGGU_         PHP variable prefix       $FINGGU_instance, $FINGGU_errors
Finggu           Class prefix              FingguAppError, FingguButton, FingguDB
finggu_          DB table prefix           finggu_users, finggu_orders
finggu:          Redis key prefix          finggu:session:x, finggu:ratelimit:ip
```

---

## Backend Standards (Node.js)

**Error Handling**
- Use class hierarchy: `FingguAppError` (base) → `FingguValidationError`, `FingguNotFoundError`, `FingguAuthError`
- Wrap all async route handlers with `fingguFn_asyncHandler`
- Global error middleware `fingguErrorHandler` registered last in app

**API Responses**
- All success: `fingguFn_sendSuccess(res, data, message, statusCode)`
- All errors: `fingguFn_sendError(res, error)` — never `res.json({ error: ... })` manually

**Validation**
- Every endpoint: Zod schema → `fingguFn_validateRequest(schema)` middleware
- Env vars: Zod schema on startup → export as `FINGGU_ENV`

**Structure**
- `controllers/` — route handlers only, no logic
- `services/` — all business logic
- `middleware/` — auth, validation, rate-limit, error handler
- `utils/` — pure functions with `fingguFn_` prefix

---

## Backend Standards (PHP)

- `declare(strict_types=1)` on every file
- PDO only — always prepared statements
- `FingguDB::fingguFn_getConnection()` singleton
- `FingguJWT` for token generation/verification
- `FingguValidator` for all input validation
- `.env` stored at `/home/username/.env` — never in `public_html`
- `fingguFn_sendSuccess()` / `fingguFn_sendError()` for all responses

---

## Frontend Standards (React)

- Named exports for components in `components/` folder
- Shared UI components: `Finggu` prefix (`FingguButton`, `FingguModal`, `FingguDataTable`)
- Forms: always `react-hook-form` + `zodResolver` — no manual `useState` form state
- Global state: Zustand stores, actions prefixed `fingguFn_`
- Custom hooks: `fingguUse` prefix (`fingguUseFetch`, `fingguUseDebounce`)
- Error boundaries: wrap every page-level component with `FingguErrorBoundary`
- Accessibility: every interactive element needs `aria-*` attributes

---

## CSS Standards

- All tokens in `:root` as `--finggu-*`
- All component classes as `finggu-*`
- Mobile-first responsive (min-width queries)
- Dark mode: `[data-theme="dark"]` selector + `prefers-color-scheme` media query
- Never hardcode hex values in components — reference semantic tokens

---

## Database Standards

**MySQL / PostgreSQL**
- Table prefix `finggu_` always
- Public-facing IDs: ULID — never expose integer PKs in API responses
- Soft deletes: `deleted_at` column — never hard delete
- Money: `DECIMAL(15,2)` — never FLOAT
- Always wrap multi-step mutations in transactions

**Redis**
- Key format: `finggu:<service>:<entity>:<id>`
- Every key MUST have a TTL
- Cache pattern: `fingguFn_cacheAside(redis, key, ttl, fetchFn)`

---

## AI Integration Standards

- Multi-provider fallback: try `FINGGU_AI_PROVIDERS` in priority order
- Always validate JSON output with Zod before using
- Prompts: stored in `prompts/` as `.md` files with `{{variable}}` placeholders
- Always `AbortSignal.timeout(30000)` on fetch calls to AI APIs
- Track usage: `fingguFn_trackAIUsage(db, { provider, model, usage })`

---

## What to NEVER generate

| Bad | Good |
|-----|------|
| `console.log(data)` | `fingguLogger.info({ data }, 'message')` |
| `res.json({ error: msg })` | `fingguFn_sendError(res, new FingguAppError(msg, 400))` |
| `SELECT * FROM users` | `SELECT id, ulid, name, email FROM finggu_users` |
| Passwords in MD5/SHA1 | `await argon2.hash(password)` |
| `.env` inside `public_html` | `.env` at `/home/username/.env` |
| `any` TypeScript type | Defined interface/type |
| Integer IDs in API responses | ULID strings |
| `npm install` in CI | `npm ci` |
| Single AI provider | Multi-provider fallback chain |
