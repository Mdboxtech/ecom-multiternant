# Setup Instructions

## Quick Setup

**Prerequisites:**
- PHP 8.1+ with MySQL extension
- Composer
- Node.js 18+
- MySQL 8.0+

**On Windows:**
```bash
# Run the quick start script
quick-start.bat
```

**On Linux/Mac:**
```bash
# Make script executable
chmod +x quick-start.sh

# Run it
./quick-start.sh
```

## Manual Setup

### 1. Backend Setup

```bash
cd ecom-backend

# Install dependencies (already done)
composer install

# Configure database
# Create database: mysql -u root -p -e "CREATE DATABASE ecom_db;"

# Run migrations
php artisan migrate

# Seed database with test data
php artisan db:seed

# Start server
php artisan serve
```

Backend will run on http://localhost:8000

### 2. Frontend Setup

```bash
cd ecom-frontend

# Install dependencies (already done)
npm install

# Configure environment
cp .env.example .env.local
# Edit .env.local and set:
# NEXT_PUBLIC_API_URL=http://localhost:8000
# NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY=your_test_key

# Start development server
npm run dev
```

Frontend will run on http://localhost:3000

## Test Accounts

After seeding:
- **Admin**: admin@ecom.test / password
- **Customer**: customer@ecom.test / password

## Paystack Test Cards

For testing payments:
- **Success**: 4084084084084081
- **Failure**: 5060666666666666666

## Next Steps

1. Visit http://localhost:3000
2. Browse products
3. Add items to cart
4. Test checkout with Paystack test card
5. Check order confirmation

See `API_TESTING_GUIDE.md` for API testing examples.
See `DEPLOYMENT_GUIDE.md` for production deployment.
