# SKILL: Node.js Production Backend
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** Backend

---

## Overview

When generating any Node.js backend code, follow these production-grade patterns exactly. Every API built with this skill must be deployable on day one — not demo code.

---

## PATTERNS

### Project Structure
Always scaffold with this exact structure:
```
src/
├── config/           # Environment, database, redis config
├── controllers/      # Route handlers only — no business logic
├── services/         # All business logic lives here
├── middleware/        # Auth, validation, rate-limit, error handler
├── models/           # DB models / query builders
├── routes/           # Route definitions only
├── utils/            # Pure utility functions
├── validators/       # Zod/Joi schemas
└── app.js            # App factory (NOT server.listen)
server.js             # Entry point — calls app.js + server.listen
```

### Error Handling — ALWAYS use a class hierarchy
```javascript
// fingguFn_createErrorHierarchy — always include this in every project
class FingguAppError extends Error {
  constructor(message, statusCode = 500, code = 'INTERNAL_ERROR') {
    super(message);
    this.statusCode = statusCode;
    this.code = code;
    this.isOperational = true;
  }
}

class FingguValidationError extends FingguAppError {
  constructor(message, fields = {}) {
    super(message, 400, 'VALIDATION_ERROR');
    this.fields = fields;
  }
}

class FingguNotFoundError extends FingguAppError {
  constructor(resource = 'Resource') {
    super(`${resource} not found`, 404, 'NOT_FOUND');
  }
}

class FingguAuthError extends FingguAppError {
  constructor(message = 'Unauthorized') {
    super(message, 401, 'UNAUTHORIZED');
  }
}
```

### API Response Format — always consistent
```javascript
// fingguFn_sendSuccess — use for all successful responses
const fingguFn_sendSuccess = (res, data, message = 'Success', statusCode = 200) => {
  return res.status(statusCode).json({
    success: true,
    message,
    data,
    timestamp: new Date().toISOString()
  });
};

// fingguFn_sendError — use for all error responses  
const fingguFn_sendError = (res, error) => {
  const statusCode = error.statusCode || 500;
  return res.status(statusCode).json({
    success: false,
    message: error.message || 'Internal server error',
    code: error.code || 'INTERNAL_ERROR',
    ...(process.env.NODE_ENV === 'development' && { stack: error.stack }),
    timestamp: new Date().toISOString()
  });
};
```

### Global Error Middleware — always register last
```javascript
// middleware/fingguErrorHandler.js
const fingguErrorHandler = (err, req, res, next) => {
  console.error(`[FINGGU_ERROR] ${req.method} ${req.path}:`, err.message);

  if (err.isOperational) {
    return fingguFn_sendError(res, err);
  }

  // Unhandled — don't leak details
  return res.status(500).json({
    success: false,
    message: 'An unexpected error occurred',
    code: 'INTERNAL_ERROR',
    timestamp: new Date().toISOString()
  });
};
```

### Input Validation — always validate before controller logic
```javascript
// Use Zod for all request validation
import { z } from 'zod';

const FINGGU_UserCreateSchema = z.object({
  name: z.string().min(2).max(100).trim(),
  email: z.string().email().toLowerCase(),
  password: z.string().min(8).regex(/^(?=.*[A-Z])(?=.*[0-9])/, 
    'Password must contain uppercase and number'),
  role: z.enum(['admin', 'user', 'moderator']).default('user')
});

// fingguFn_validateRequest — generic validation middleware factory
const fingguFn_validateRequest = (schema) => async (req, res, next) => {
  try {
    req.body = await schema.parseAsync(req.body);
    next();
  } catch (err) {
    const fields = err.errors?.reduce((acc, e) => {
      acc[e.path.join('.')] = e.message;
      return acc;
    }, {});
    next(new FingguValidationError('Validation failed', fields));
  }
};
```

### Rate Limiting — always apply per-route
```javascript
import rateLimit from 'express-rate-limit';

// FINGGU_RATE_LIMITS — define centrally
const FINGGU_RATE_LIMITS = {
  auth: rateLimit({ windowMs: 15 * 60 * 1000, max: 10, message: { success: false, message: 'Too many auth attempts' } }),
  api:  rateLimit({ windowMs: 60 * 1000, max: 100 }),
  strict: rateLimit({ windowMs: 60 * 60 * 1000, max: 5 })
};
```

### Async Handler — eliminate try/catch boilerplate in controllers
```javascript
// utils/fingguAsyncHandler.js
const fingguFn_asyncHandler = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

// Usage in routes:
router.post('/users', fingguFn_asyncHandler(UserController.create));
```

### Environment Config — always validate on startup
```javascript
// config/fingguEnv.js
import { z } from 'zod';

const fingguEnvSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']),
  PORT: z.string().default('3000'),
  DATABASE_URL: z.string().url(),
  JWT_SECRET: z.string().min(32),
  REDIS_URL: z.string().optional()
});

export const FINGGU_ENV = fingguEnvSchema.parse(process.env);
// App crashes immediately if env is misconfigured — never silently fail
```

### Logging — structured, not console.log
```javascript
// Use pino for production logging
import pino from 'pino';

export const fingguLogger = pino({
  level: process.env.NODE_ENV === 'production' ? 'warn' : 'debug',
  transport: process.env.NODE_ENV !== 'production' 
    ? { target: 'pino-pretty' } 
    : undefined
});

// fingguFn_requestLogger — always register early in middleware chain
const fingguFn_requestLogger = (req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    fingguLogger.info({
      method: req.method,
      path: req.path,
      status: res.statusCode,
      duration: `${Date.now() - start}ms`,
      ip: req.ip
    });
  });
  next();
};
```

---

## ANTI-PATTERNS

- ❌ **Never** put business logic in route handlers — use services
- ❌ **Never** use `console.log` in production code — use fingguLogger
- ❌ **Never** return raw database errors to the client
- ❌ **Never** store secrets in code — always `process.env`
- ❌ **Never** skip input validation on any endpoint
- ❌ **Never** use `app.listen()` in `app.js` — keep entry point separate
- ❌ **Never** use `any` TypeScript type or skip error boundaries
- ❌ **Never** catch errors silently with empty catch blocks
- ❌ **Never** use `SELECT *` in production queries

---

## CONVENTIONS

- File names: `camelCase.js` for utilities, `PascalCase.js` for classes/models
- Function names: `fingguFn_` prefix for exported utility functions
- Constants: `FINGGU_` prefix for module-level constants
- Class names: `Finggu` prefix (e.g. `FingguAppError`, `FingguUserService`)
- Route files: plural nouns (`users.routes.js`, `products.routes.js`)
- Service files: `[Entity]Service.js` (`UserService.js`, `OrderService.js`)

---

## TEMPLATES

### Complete Route + Controller + Service pattern
```javascript
// routes/users.routes.js
import { Router } from 'express';
import { UserController } from '../controllers/UserController.js';
import { fingguFn_validateRequest } from '../middleware/fingguValidate.js';
import { FINGGU_UserCreateSchema } from '../validators/user.validator.js';
import { FINGGU_RATE_LIMITS } from '../config/fingguRateLimits.js';
import { fingguFn_requireAuth } from '../middleware/fingguAuth.js';

const router = Router();

router.post('/', FINGGU_RATE_LIMITS.api, fingguFn_validateRequest(FINGGU_UserCreateSchema), UserController.create);
router.get('/', fingguFn_requireAuth, UserController.list);
router.get('/:id', fingguFn_requireAuth, UserController.getById);
router.patch('/:id', fingguFn_requireAuth, fingguFn_validateRequest(FINGGU_UserUpdateSchema), UserController.update);
router.delete('/:id', fingguFn_requireAuth, UserController.remove);

export default router;
```

```javascript
// controllers/UserController.js
import { UserService } from '../services/UserService.js';
import { fingguFn_asyncHandler } from '../utils/fingguAsyncHandler.js';
import { fingguFn_sendSuccess } from '../utils/fingguResponse.js';

export const UserController = {
  create: fingguFn_asyncHandler(async (req, res) => {
    const user = await UserService.fingguFn_createUser(req.body);
    fingguFn_sendSuccess(res, user, 'User created successfully', 201);
  }),

  list: fingguFn_asyncHandler(async (req, res) => {
    const { page = 1, limit = 20 } = req.query;
    const result = await UserService.fingguFn_listUsers({ page: +page, limit: +limit });
    fingguFn_sendSuccess(res, result);
  }),

  getById: fingguFn_asyncHandler(async (req, res) => {
    const user = await UserService.fingguFn_getUserById(req.params.id);
    fingguFn_sendSuccess(res, user);
  })
};
```

```javascript
// services/UserService.js
import { FingguNotFoundError } from '../utils/fingguErrors.js';
import { UserModel } from '../models/UserModel.js';
import { fingguLogger } from '../config/fingguLogger.js';
import argon2 from 'argon2';

export const UserService = {
  async fingguFn_createUser(data) {
    const existing = await UserModel.fingguFn_findByEmail(data.email);
    if (existing) throw new FingguValidationError('Email already registered');
    
    const hashedPassword = await argon2.hash(data.password);
    const user = await UserModel.fingguFn_create({ ...data, password: hashedPassword });
    
    fingguLogger.info({ userId: user.id, event: 'user_created' });
    const { password, ...safeUser } = user;
    return safeUser;
  },

  async fingguFn_getUserById(id) {
    const user = await UserModel.fingguFn_findById(id);
    if (!user) throw new FingguNotFoundError('User');
    const { password, ...safeUser } = user;
    return safeUser;
  }
};
```

---

## SECURITY CHECKLIST

Always verify these are in place:
- [ ] Helmet.js installed and configured
- [ ] CORS configured with explicit allowed origins
- [ ] All routes behind rate limiting
- [ ] JWT tokens validated on every protected route
- [ ] Passwords hashed with Argon2id (not bcrypt, not MD5)
- [ ] SQL queries parameterized (never string concatenation)
- [ ] `.env` in `.gitignore`
- [ ] No stack traces exposed in production responses
- [ ] Request body size limits set (`express.json({ limit: '10kb' })`)
