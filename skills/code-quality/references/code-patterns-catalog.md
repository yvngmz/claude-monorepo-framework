# Code Patterns Catalog

> **Note**: The snippets below illustrate patterns, not specific solutions. Adapt the style to your project's language and conventions.

## Deep Nesting — Flatten with Early Returns

### Avoid

```javascript
function processOrder(order) {
  if (order) {
    if (order.items.length > 0) {
      if (order.payment) {
        if (order.payment.method === 'card') {
          chargeCard(order.payment);
          return { status: 'charged' };
        } else {
          return { status: 'unsupported' };
        }
      } else {
        return { status: 'no_payment' };
      }
    } else {
      return { status: 'empty' };
    }
  }
  return { status: 'invalid' };
}
```

### Prefer

```javascript
function processOrder(order) {
  if (!order) return { status: 'invalid' };
  if (order.items.length === 0) return { status: 'empty' };
  if (!order.payment) return { status: 'no_payment' };
  if (order.payment.method !== 'card') return { status: 'unsupported' };

  chargeCard(order.payment);
  return { status: 'charged' };
}
```

---

## Magic Values — Extract Named Constants

### Avoid

```python
if user.login_attempts > 5:
    lock_account(user)

if time.time() - user.last_login > 86400:
    send_inactive_notification(user)
```

### Prefer

```python
MAX_LOGIN_ATTEMPTS = 5
INACTIVITY_THRESHOLD_SECONDS = 86400  # 24 hours

if user.login_attempts > MAX_LOGIN_ATTEMPTS:
    lock_account(user)

if time.time() - user.last_login > INACTIVITY_THRESHOLD_SECONDS:
    send_inactive_notification(user)
```

---

## Error Handling — Propagate with Context

### Avoid

```go
result, err := db.Query("SELECT * FROM users WHERE id = ?", id)
if err != nil {
    log.Println(err)  // silent failure — caller doesn't know
    return nil
}
```

### Prefer

```go
result, err := db.Query("SELECT * FROM users WHERE id = ?", id)
if err != nil {
    return nil, fmt.Errorf("querying user %d: %w", id, err)  // propagate with context
}
```

---

## Input Validation — Validate at Boundaries

### Avoid

```typescript
// Validation scattered in internal function
function calculateDiscount(user: User, order: Order): number {
  if (!user.email) throw new Error('Missing email');  // too deep
  if (order.total < 0) throw new Error('Invalid total');
  // ...calculation
}
```

### Prefer

```typescript
// Validation at the boundary (controller/handler)
function handleDiscountRequest(req: Request, res: Response) {
  const { email, total } = req.body;
  if (!email) return res.status(400).json({ error: 'Email is required' });
  if (total < 0) return res.status(400).json({ error: 'Total must be positive' });

  const discount = calculateDiscount(user, order);  // internal function trusts its inputs
  res.json({ discount });
}
```

---

## Duplication — Extract Before Third Instance

### First occurrence — fine

```javascript
// In login handler
const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
```

### Second occurrence — still acceptable

```javascript
// In register handler
const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
```

### Third occurrence — extract

```javascript
// In shared utility
function generateAuthToken(userId: string): string {
  return jwt.sign({ userId }, JWT_SECRET, { expiresIn: '7d' });
}

// Used everywhere
const token = generateAuthToken(user.id);
```

---

## Silent Failure — Never Catch and Ignore

### Avoid

```python
try:
    send_notification(user, message)
except Exception:
    pass  # Nobody knows this failed
```

### Prefer

```python
try:
    send_notification(user, message)
except NotificationError as e:
    logger.error(f"Failed to notify user {user.id}: {e}")
    # Either: propagate, retry, or mark as failed in DB
    mark_notification_failed(user.id, str(e))
```

---

## God Function — Split by Responsibility

### Avoid

```javascript
function handleRegistration(req, res) {
  // validates input
  if (!req.body.email || !req.body.password) {
    return res.status(400).json({ error: 'Missing fields' });
  }
  // hashes password
  const hash = await bcrypt.hash(req.body.password, 10);
  // saves to database
  const user = await db.user.create({ email: req.body.email, password: hash });
  // generates token
  const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
  // sends welcome email
  await emailService.send(user.email, 'Welcome', '<h1>Welcome!</h1>');
  // logs analytics
  analytics.track('user_registered', { userId: user.id });
  return res.json({ token });
}
```

### Prefer

```javascript
function handleRegistration(req, res) {
  validateRegistrationInput(req.body);        // throws on invalid
  const user = await createUser(req.body);     // hash + save
  const token = generateAuthToken(user.id);    // token generation
  await sendWelcomeEmail(user);                // email (non-blocking)
  trackEvent('user_registered', { userId: user.id });
  return res.json({ token });
}
```

Each extracted function has a single responsibility and can be tested independently.
