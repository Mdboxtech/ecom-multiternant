#!/bin/bash

# E-Commerce Platform - Quick Start Script
# This script helps you get the project running quickly

set -e

echo "🚀 E-Commerce Platform - Quick Start"
echo "===================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if we're in the right directory
if [ ! -d "ecom-backend" ] || [ ! -d "ecom-frontend" ]; then
    echo -e "${RED}Error: Please run this script from the ECOM root directory${NC}"
    exit 1
fi

echo "📦 Step 1: Backend Setup"
echo "------------------------"

cd ecom-backend

# Check if vendor directory exists
if [ ! -d "vendor" ]; then
    echo -e "${YELLOW}Dependencies not installed. Please run: composer install${NC}"
    exit 1
fi

# Check if database is configured
echo -e "${YELLOW}⚠️  Make sure MySQL is running and ecom_db database exists${NC}"
echo "You can create it with: mysql -u root -p -e 'CREATE DATABASE ecom_db;'"
echo ""

read -p "Do you want to run migrations and seed the database? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Running migrations..."
    php artisan migrate --force
    echo "Seeding database..."
    php artisan db:seed --force
    echo -e "${GREEN}✓ Database setup complete${NC}"
fi

cd ..

echo ""
echo "✅ Setup Complete!"
echo "================="
echo ""
echo "🎯 Next Steps:"
echo ""
echo "1. Start the backend server:"
echo "   cd ecom-backend && php artisan serve"
echo "   Backend will run on http://localhost:8000"
echo ""
echo "2. Start the frontend server (in a new terminal):"
echo "   cd ecom-frontend && npm run dev"
echo "   Frontend will run on http://localhost:3000"
echo ""
echo "3. Default test credentials:"
echo "   Admin: admin@ecom.test / password"
echo "   Customer: customer@ecom.test / password"
echo ""
echo "4. Test the API:"
echo "   curl http://localhost:8000/api"
echo ""
echo "📚 For more information, see README.md and API_TESTING_GUIDE.md"
echo ""
echo -e "${GREEN}Happy coding! 🎉${NC}"
