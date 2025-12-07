# API Examples & Testing Guide

## Testing with cURL

### 1. Register a New User

```bash
curl -X POST http://localhost:8000/api/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "phone": "+2348012345678"
  }'
```

**Response:**
```json
{
  "user": {
    "id": 1,
    "name": "Test User",
    "email": "test@example.com",
    "role": "customer"
  },
  "token": "1|xxxxxxxxxxxx"
}
```

### 2. Login

```bash
curl -X POST http://localhost:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### 3. Get Products

```bash
curl http://localhost:8000/api/products?page=1&per_page=12
```

**Response:**
```json
{
  "data": [
    {
      "id": 1,
      "sku": "SKU-ABC123",
      "name": "Sample Product",
      "slug": "sample-product",
      "description": "Product description",
      "price": 50000,
      "stock": 10,
      "images": ["https://..."],
      "category": {
        "id": 1,
        "name": "Electronics"
      }
    }
  ],
  "current_page": 1,
  "last_page": 5,
  "total": 50
}
```

### 4. Add to Cart

```bash
curl -X POST http://localhost:8000/api/cart \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": 1,
    "quantity": 2,
    "session_id": "test-session-123"
  }'
```

### 5. Get Cart

```bash
curl http://localhost:8000/api/cart?session_id=test-session-123
```

### 6. Initialize Checkout

```bash
curl -X POST http://localhost:8000/api/checkout/init \
  -H "Content-Type: application/json" \
  -d '{
    "session_id": "test-session-123",
    "customer": {
      "name": "John Doe",
      "email": "john@example.com",
      "phone": "+2348012345678"
    },
    "shipping": {
      "address": "123 Test Street",
      "city": "Lagos",
      "state": "Lagos"
    }
  }'
```

**Response:**
```json
{
  "message": "Checkout initialized",
  "order": {
    "id": 1,
    "order_number": "ORD-ABC123XYZ",
    "total_amount": 100000,
    "status": "pending"
  },
  "payment": {
    "authorization_url": "https://checkout.paystack.com/...",
    "access_code": "xxx",
    "reference": "PAY-XXX"
  }
}
```

### 7. Verify Payment

```bash
curl -X POST http://localhost:8000/api/payments/verify \
  -H "Content-Type: application/json" \
  -d '{
    "reference": "PAY-XXX"
  }'
```

### 8. Get WhatsApp Link

```bash
curl http://localhost:8000/api/orders/1/whatsapp-link
```

**Response:**
```json
{
  "whatsapp_link": "https://wa.me/2348012345678?text=Hello%2C%20I%20just...",
  "order": {
    "id": 1,
    "order_number": "ORD-ABC123XYZ"
  }
}
```

### 9. Paystack Webhook Simulation

```bash
# Generate signature
SECRET="sk_test_xxxxx"
PAYLOAD='{"event":"charge.success","data":{"reference":"PAY-XXX","status":"success"}}'
SIGNATURE=$(echo -n "$PAYLOAD" | openssl dgst -sha512 -hmac "$SECRET")

curl -X POST http://localhost:8000/api/webhooks/paystack \
  -H "Content-Type: application/json" \
  -H "x-paystack-signature: $SIGNATURE" \
  -d "$PAYLOAD"
```

### 10. Admin Endpoints (with auth token)

```bash
# Get all orders (admin)
curl http://localhost:8000/api/admin/orders \
  -H "Authorization: Bearer 1|xxxxx"

# Create product (admin)
curl -X POST http://localhost:8000/api/admin/products \
  -H "Authorization: Bearer 1|xxxxx" \
  -H "Content-Type: application/json" \
  -d '{
    "sku": "NEW-SKU-001",
    "name": "New Product",
    "slug": "new-product",
    "description": "Product description",
    "price": 599.99,
    "stock": 50,
    "category_id": 1,
    "images": ["https://..."],
    "is_active": true
  }'
```

## Testing Paystack Integration

### Test Cards (Paystack Test Mode)

**Successful Transaction:**
```
Card Number: 4084084084084081
CVV: 408
Expiry: 12/25
PIN: 0000
OTP: 123456
```

**Failed Transaction:**
```
Card Number: 5060666666666666666
CVV: 123
Expiry: 12/25
```

### Testing Webhook Locally

Use tools like ngrok to expose local server:

```bash
# Install ngrok
npm install -g ngrok

# Expose local server
ngrok http 8000

# Copy the HTTPS URL and add to Paystack webhook settings
# Example: https://abc123.ngrok.io/api/webhooks/paystack
```

## Running Tests

### Backend Unit Tests

```bash
cd ecom-backend

# Run all tests
php artisan test

# Run specific test file
php artisan test tests/Feature/CheckoutTest.php

# Run specific test method
php artisan test --filter test_can_initialize_checkout

# With coverage
php artisan test --coverage --min=80
```

### Frontend Unit Tests

```bash
cd ecom-frontend

# Run all tests
npm test

# Run specific test file
npm test ProductCard.test.tsx

# Watch mode
npm run test:watch

# Coverage report
npm run test:coverage
```

### E2E Tests

```bash
cd ecom-frontend

# Open Cypress
npm run cypress

# Run headless
npm run cypress:headless

# Run specific test
npx cypress run --spec "cypress/e2e/checkout.cy.js"
```

## Load Testing with Apache Bench

```bash
# Test product listing endpoint
ab -n 1000 -c 10 http://localhost:8000/api/products

# Test with POST data
ab -n 100 -c 5 -p post_data.json -T application/json \
  http://localhost:8000/api/cart
```

## Database Testing

```bash
# Reset database and seed
php artisan migrate:fresh --seed

# Run specific seeder
php artisan db:seed --class=ProductSeeder

# Create test data
php artisan tinker
>>> \App\Models\Product::factory()->count(100)->create();
```

## Debugging Tips

### Backend Debugging

```bash
# Enable debug mode
APP_DEBUG=true

# View logs
tail -f storage/logs/laravel.log

# Clear cache
php artisan cache:clear
php artisan config:clear
php artisan route:clear
```

### Frontend Debugging

```bash
# Check build errors
npm run build

# View console logs
# Open browser DevTools (F12)

# Check network requests
# DevTools → Network tab
```

### Common Issues

**Issue: CORS error**
```bash
# Backend: Update config/cors.php
'allowed_origins' => ['http://localhost:3000'],
```

**Issue: Session cart not persisting**
```bash
# Check session_id in localStorage
# Clear browser storage and try again
```

**Issue: Paystack payment not loading**
```bash
# Verify script is loaded
console.log(window.PaystackPop);

# Check public key is set
console.log(process.env.NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY);
```

## Performance Benchmarks

Expected performance metrics:

- **Product List API:** < 200ms
- **Cart Operations:** < 100ms
- **Checkout Init:** < 500ms
- **Webhook Processing:** < 300ms
- **Frontend Page Load:** < 2s

## Security Testing

### Test SQL Injection

```bash
# Should be prevented by Eloquent ORM
curl "http://localhost:8000/api/products?q='; DROP TABLE products; --"
```

### Test XSS

```bash
# Should be sanitized
curl -X POST http://localhost:8000/api/register \
  -H "Content-Type: application/json" \
  -d '{"name":"<script>alert(1)</script>",...}'
```

### Test Rate Limiting

```bash
# Rapid fire requests (should be rate limited)
for i in {1..100}; do
  curl http://localhost:8000/api/products &
done
```

## CI/CD Testing

### GitHub Actions Workflow Test

```bash
# Run locally with act
act -j test

# Or push to GitHub
git push origin feature-branch
# Check Actions tab on GitHub
```

## Monitoring & Logging

### View Application Logs

```bash
# Laravel logs
tail -f ecom-backend/storage/logs/laravel.log

# Next.js logs (during dev)
# Check terminal where npm run dev is running

# Production logs
# Check your hosting platform's log viewer
```

### Database Query Logging

```php
// In Laravel, enable query log
DB::enableQueryLog();
// ... run queries ...
dd(DB::getQueryLog());
```

## Acceptance Criteria Checklist

- [ ] User can browse products
- [ ] User can search and filter products
- [ ] User can add products to cart
- [ ] Cart persists across sessions
- [ ] User can proceed to checkout
- [ ] Checkout form validates correctly
- [ ] Paystack payment initializes
- [ ] Webhook processes payment correctly
- [ ] Order status updates to "paid"
- [ ] WhatsApp link generates correctly
- [ ] Admin can manage products
- [ ] Admin can view all orders
- [ ] All tests pass
- [ ] CI/CD pipeline runs successfully

---

For more information, see the main README.md
