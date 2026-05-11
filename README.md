# E-Commerce Platform

A production-ready e-commerce platform built with Laravel (backend) and Next.js (frontend), featuring Paystack payment integration and WhatsApp order notifications.

## 🚀 Features

### Backend (Laravel)
- RESTful API with Laravel 10
- Laravel Sanctum authentication
- Product & Category management
- Server-side cart management
- Paystack payment integration
- Webhook processing for payment verification
- WhatsApp notifications (wa.me links or API)
- Admin panel endpoints
- Comprehensive testing with PHPUnit
- MySQL/PostgreSQL database
- S3-compatible file storage support

### Frontend (Next.js)
- Server-Side Rendering (SSR) and Static Site Generation (SSG)
- React 18 with TypeScript
- Tailwind CSS for styling
- Zustand for state management
- Paystack inline payment integration
- Shopping cart with localStorage sync
- Responsive design
- Form validation with React Hook Form
- Toast notifications
- Jest + React Testing Library for unit tests
- Cypress for E2E tests

### CI/CD
- GitHub Actions workflows
- Automated testing on push/PR
- Linting and code quality checks
- Automated deployment pipelines

## 📋 Prerequisites

- PHP 8.1 or higher
- Composer
- Node.js 18 or higher
- MySQL 8.0+ or PostgreSQL
- Git

## 🛠️ Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd ECOM
```

### 2. Backend Setup

```bash
cd ecom-backend

# Install PHP dependencies
composer install

# Copy environment file
cp .env.example .env

# Generate application key
php artisan key:generate

# Configure database in .env
# DB_DATABASE=ecom_db
# DB_USERNAME=root
# DB_PASSWORD=

# Configure Paystack
# PAYSTACK_SECRET_KEY=sk_test_xxxxx
# PAYSTACK_PUBLIC_KEY=pk_test_xxxxx

# Configure WhatsApp
# WHATSAPP_PHONE_NUMBER=+2348012345678
# WHATSAPP_USE_API=false

# Run migrations
php artisan migrate

# Seed database with sample data
php artisan db:seed

# Start development server
php artisan serve
```

The API will be available at `http://localhost:8000`

### 3. Frontend Setup

```bash
cd ../ecom-frontend

# Install Node dependencies
npm install

# Copy environment file
cp .env.example .env.local

# Configure environment variables
# NEXT_PUBLIC_API_URL=http://localhost:8000/api
# NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY=pk_test_xxxxx

# Run development server
npm run dev
```

The frontend will be available at `http://localhost:3000`

## 🧪 Testing

### Backend Tests

```bash
cd ecom-backend

# Run all tests
php artisan test

# Run with coverage
php artisan test --coverage

# Run specific test suite
php artisan test --testsuite=Feature
```

### Frontend Tests

```bash
cd ecom-frontend

# Run unit tests
npm test

# Run with coverage
npm run test:coverage

# Run E2E tests
npm run e2e
```

## 📚 API Documentation

### Authentication

```bash
# Register
POST /api/register
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "phone": "+2348012345678"
}

# Login
POST /api/login
{
  "email": "john@example.com",
  "password": "password123"
}
```

### Products

```bash
# List products
GET /api/products?q=search&category=1&page=1

# Get product details
GET /api/products/{slug}
```

### Cart

```bash
# Get cart
GET /api/cart?session_id=xxx

# Add to cart
POST /api/cart
{
  "product_id": 1,
  "quantity": 2,
  "session_id": "xxx"
}

# Update cart item
PUT /api/cart/{productId}
{
  "quantity": 5,
  "session_id": "xxx"
}

# Remove from cart
DELETE /api/cart/{productId}?session_id=xxx
```

### Checkout

```bash
# Initialize checkout
POST /api/checkout/init
{
  "session_id": "xxx",
  "customer": {
    "name": "John Doe",
    "email": "john@example.com",
    "phone": "+2348012345678"
  },
  "shipping": {
    "address": "123 Street",
    "city": "Lagos",
    "state": "Lagos"
  }
}
```

### Webhooks

```bash
# Paystack webhook
POST /api/webhooks/paystack
Headers: x-paystack-signature
```

## 🔐 Default Credentials

After seeding the database:

**Admin:**
- Email: admin@ecom.test
- Password: password

**Customer:**
- Email: customer@ecom.test
- Password: password

## 🌐 Deployment

### Backend Deployment (Laravel)

1. **Configure production environment:**
   ```bash
   APP_ENV=production
   APP_DEBUG=false
   APP_URL=https://api.yourdomain.com
   ```

2. **Setup database and run migrations:**
   ```bash
   php artisan migrate --force
   ```

3. **Configure Paystack webhook:**
   - Go to Paystack Dashboard → Settings → Webhooks
   - Add webhook URL: `https://api.yourdomain.com/api/webhooks/paystack`

4. **Configure CORS for frontend domain**

5. **Setup queue workers for background jobs**

6. **Configure S3 storage for production**

### Frontend Deployment (Vercel/Netlify)

1. **Build the project:**
   ```bash
   npm run build
   ```

2. **Configure environment variables on hosting platform:**
   - `NEXT_PUBLIC_API_URL`
   - `NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY`

3. **Deploy:**
   ```bash
   # For Vercel
   vercel --prod

   # For Netlify
   netlify deploy --prod
   ```

## 📦 Project Structure

```
ECOM/
├── ecom-backend/           # Laravel API
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/
│   │   │   └── Middleware/
│   │   ├── Models/
│   │   └── Services/
│   ├── database/
│   │   ├── factories/
│   │   ├── migrations/
│   │   └── seeders/
│   ├── routes/
│   │   └── api.php
│   └── tests/
│       └── Feature/
│
└── ecom-frontend/          # Next.js App
    ├── src/
    │   ├── app/            # Next.js 14 routes
    │   ├── components/
    │   ├── lib/            # Utilities & API client
    │   ├── store/          # Zustand stores
    │   └── types/          # TypeScript types
    ├── cypress/            # E2E tests
    └── public/
```

## 🔧 Configuration

### Paystack Setup

1. Create account at [Paystack](https://paystack.com)
2. Get API keys from Dashboard → Settings → API Keys & Webhooks
3. Configure test keys for development
4. Configure live keys for production
5. Add webhook URL in Paystack dashboard

### WhatsApp Setup

**Option A: wa.me Links (Recommended for MVP)**
- Set `WHATSAPP_USE_API=false`
- Set `WHATSAPP_PHONE_NUMBER=+2348012345678`
- Users will be redirected to WhatsApp with pre-filled message

**Option B: WhatsApp Business API**
- Set `WHATSAPP_USE_API=true`
- Configure API credentials
- Requires WhatsApp Business API access

## 🐛 Troubleshooting

### Backend Issues

**Database connection error:**
```bash
# Check database credentials in .env
# Ensure MySQL/PostgreSQL is running
php artisan config:clear
php artisan cache:clear
```

**Paystack webhook not working:**
- Verify webhook signature verification
- Check Paystack dashboard for failed webhooks
- Review webhook logs in `webhook_logs` table

### Frontend Issues

**API connection error:**
- Verify `NEXT_PUBLIC_API_URL` is correct
- Check CORS configuration on backend
- Ensure backend server is running

**Paystack payment not loading:**
- Verify `NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY`
- Check browser console for errors
- Ensure Paystack script is loaded

## 📝 Security Checklist

- [ ] Environment variables secured
- [ ] Paystack webhook signature verification enabled
- [ ] CORS configured for production domains
- [ ] Rate limiting enabled on API endpoints
- [ ] SQL injection protection via Eloquent ORM
- [ ] XSS protection via input sanitization
- [ ] CSRF protection enabled
- [ ] HTTPS enforced in production
- [ ] Database backups configured
- [ ] Error logging and monitoring setup

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📄 License

MIT License - see LICENSE file for details

## 🙋 Support

For issues and questions:
- Open an issue on GitHub
- Email: support@yourdomain.com

## 🎯 Roadmap

- [ ] Admin dashboard UI
- [ ] Order tracking system
- [ ] Email notifications
- [ ] Multiple payment providers
- [ ] Product reviews and ratings
- [ ] Wishlist functionality
- [ ] Advanced search and filters
- [ ] Multi-currency support
- [ ] Mobile app (React Native)

---

Built with ❤️ using Laravel and Next.js
"# ecom-multiternant" 
