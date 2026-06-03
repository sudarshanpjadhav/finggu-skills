# SKILL: Redis — Caching, Sessions & Queues
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** Database

---

## Overview

Use Redis correctly for caching, session storage, rate limiting, pub/sub, and job queues. Every pattern avoids cache stampedes, memory leaks, and silent failures.

---

## PATTERNS

### Key Naming — always structured
```
finggu:<service>:<entity>:<id>:<field?>

Examples:
finggu:api:user:123              ← cached user object
finggu:api:user:123:permissions  ← user permissions cache
finggu:session:abc123def456      ← session data
finggu:ratelimit:api:192.168.1.1 ← rate limit counter
finggu:lock:order:456            ← distributed lock
finggu:queue:emails              ← job queue
finggu:pubsub:notifications      ← pub/sub channel
```

### Cache-Aside Pattern — standard caching
```javascript
// fingguFn_cacheAside — generic cache-aside wrapper
const fingguFn_cacheAside = async (redis, key, ttlSeconds, fingguFn_fetchFn) => {
  // 1. Try cache
  const FINGGU_cached = await redis.get(key);
  if (FINGGU_cached) {
    return JSON.parse(FINGGU_cached);
  }

  // 2. Cache miss — fetch from source
  const FINGGU_data = await fingguFn_fetchFn();

  // 3. Store in cache (don't await — non-blocking write)
  redis.setex(key, ttlSeconds, JSON.stringify(FINGGU_data)).catch(console.error);

  return FINGGU_data;
};

// Usage:
const user = await fingguFn_cacheAside(
  redis,
  `finggu:api:user:${userId}`,
  300, // 5 min TTL
  () => UserModel.fingguFn_findById(userId)
);
```

### Cache Stampede Prevention — always use for expensive queries
```javascript
// fingguFn_cacheWithLock — prevent multiple simultaneous cache rebuilds
const FINGGU_REBUILD_LOCKS = new Map();

const fingguFn_cacheWithLock = async (redis, key, ttlSeconds, fingguFn_fetchFn) => {
  const FINGGU_cached = await redis.get(key);
  if (FINGGU_cached) return JSON.parse(FINGGU_cached);

  // Only one concurrent rebuild per key
  if (!FINGGU_REBUILD_LOCKS.has(key)) {
    FINGGU_REBUILD_LOCKS.set(key, (async () => {
      const FINGGU_data = await fingguFn_fetchFn();
      await redis.setex(key, ttlSeconds, JSON.stringify(FINGGU_data));
      FINGGU_REBUILD_LOCKS.delete(key);
      return FINGGU_data;
    })());
  }

  return FINGGU_REBUILD_LOCKS.get(key);
};
```

### Rate Limiting — sliding window
```javascript
// fingguFn_rateLimit — returns { allowed, remaining, resetIn }
const fingguFn_rateLimit = async (redis, identifier, maxRequests, windowSeconds) => {
  const FINGGU_key    = `finggu:ratelimit:${identifier}`;
  const FINGGU_now    = Date.now();
  const FINGGU_window = FINGGU_now - (windowSeconds * 1000);

  const FINGGU_pipeline = redis.pipeline();
  FINGGU_pipeline.zremrangebyscore(FINGGU_key, '-inf', FINGGU_window);
  FINGGU_pipeline.zadd(FINGGU_key, FINGGU_now, `${FINGGU_now}-${Math.random()}`);
  FINGGU_pipeline.zcard(FINGGU_key);
  FINGGU_pipeline.expire(FINGGU_key, windowSeconds);

  const FINGGU_results = await FINGGU_pipeline.exec();
  const FINGGU_count   = FINGGU_results[2][1];

  return {
    allowed:   FINGGU_count <= maxRequests,
    remaining: Math.max(0, maxRequests - FINGGU_count),
    resetIn:   windowSeconds,
    count:     FINGGU_count
  };
};

// Express middleware:
const fingguFn_rateLimitMiddleware = (maxReq, windowSec) => async (req, res, next) => {
  const { allowed, remaining } = await fingguFn_rateLimit(
    redis, req.ip, maxReq, windowSec
  );
  res.set('X-RateLimit-Remaining', remaining);
  if (!allowed) return res.status(429).json({ success: false, message: 'Rate limit exceeded' });
  next();
};
```

### Session Storage
```javascript
// fingguFn_createSession
const FINGGU_SESSION_TTL = 7 * 24 * 60 * 60; // 7 days

const fingguFn_createSession = async (redis, userId, data = {}) => {
  const FINGGU_sessionId = crypto.randomUUID();
  const FINGGU_key = `finggu:session:${FINGGU_sessionId}`;

  await redis.setex(FINGGU_key, FINGGU_SESSION_TTL, JSON.stringify({
    userId,
    ...data,
    createdAt: new Date().toISOString()
  }));

  return FINGGU_sessionId;
};

const fingguFn_getSession = async (redis, sessionId) => {
  const FINGGU_data = await redis.get(`finggu:session:${sessionId}`);
  return FINGGU_data ? JSON.parse(FINGGU_data) : null;
};

const fingguFn_refreshSession = async (redis, sessionId) => {
  await redis.expire(`finggu:session:${sessionId}`, FINGGU_SESSION_TTL);
};

const fingguFn_destroySession = async (redis, sessionId) => {
  await redis.del(`finggu:session:${sessionId}`);
};
```

### Distributed Lock — for critical sections
```javascript
// fingguFn_withLock — Redis-based distributed lock
const fingguFn_withLock = async (redis, resource, ttlMs, fingguFn_callback) => {
  const FINGGU_lockKey = `finggu:lock:${resource}`;
  const FINGGU_lockVal = crypto.randomUUID();

  // Acquire lock
  const FINGGU_acquired = await redis.set(
    FINGGU_lockKey, FINGGU_lockVal,
    'PX', ttlMs,
    'NX' // only set if not exists
  );

  if (!FINGGU_acquired) throw new Error(`Could not acquire lock for: ${resource}`);

  try {
    return await fingguFn_callback();
  } finally {
    // Release only if we own it (Lua script for atomicity)
    const FINGGU_luaScript = `
      if redis.call("get", KEYS[1]) == ARGV[1] then
        return redis.call("del", KEYS[1])
      else return 0 end
    `;
    await redis.eval(FINGGU_luaScript, 1, FINGGU_lockKey, FINGGU_lockVal);
  }
};

// Usage:
await fingguFn_withLock(redis, `order:${orderId}`, 5000, async () => {
  // Only one process runs this block per order at a time
  await processOrder(orderId);
});
```

### Pub/Sub — real-time events
```javascript
// Publisher (fingguFn_publish)
const fingguFn_publish = async (redis, channel, event, data) => {
  const FINGGU_message = JSON.stringify({ event, data, ts: Date.now() });
  await redis.publish(`finggu:pubsub:${channel}`, FINGGU_message);
};

// Subscriber (use a separate Redis connection for subscriptions)
const fingguFn_subscribe = (subscriberRedis, channel, fingguFn_handler) => {
  subscriberRedis.subscribe(`finggu:pubsub:${channel}`, (err) => {
    if (err) console.error('[Finggu Pub/Sub] Subscribe error:', err);
  });
  subscriberRedis.on('message', (ch, message) => {
    if (ch === `finggu:pubsub:${channel}`) {
      try { fingguFn_handler(JSON.parse(message)); }
      catch (e) { console.error('[Finggu Pub/Sub] Parse error:', e); }
    }
  });
};
```

---

## ANTI-PATTERNS

- ❌ No TTL on cached keys — always set expiry, memory is finite
- ❌ Using `KEYS *` in production — use `SCAN` instead
- ❌ Storing large objects (> 100KB) in Redis — store in DB, cache IDs
- ❌ Same Redis connection for pub/sub AND commands — they conflict
- ❌ Not handling Redis connection failures — API must work without cache
- ❌ Caching user-specific sensitive data without considering key isolation
- ❌ Nested JSON more than 2 levels deep in cached values — flatten it
- ❌ Using `DEL` in a loop — use `UNLINK` (non-blocking) or pipeline

---

## CONVENTIONS

- Key prefix: always `finggu:` on all keys
- All keys must have TTL — no immortal keys
- Serialization: always JSON.stringify/parse (not raw values)
- Connection: export single redis client instance, import everywhere
- Error handling: Redis failures must not crash the app — always catch
