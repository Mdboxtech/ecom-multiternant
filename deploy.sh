#!/bin/bash

# Laravel Deployment Script for VPS
# Save this as deploy.sh and run: bash deploy.sh

echo "=================================="
echo "Laravel Deployment to VPS"
echo "=================================="
echo ""

# Navigate to project directory
cd /var/www/ecom-backend || exit

# Pull latest changes (if using Git)
echo "Pulling latest changes..."
git pull origin main

# Install dependencies
echo "Installing composer dependencies..."
composer install --optimize-autoloader --no-dev

# Clear and optimize
echo "Clearing caches..."
php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear

# Optimize for production
echo "Optimizing for production..."
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations
echo "Running migrations..."
php artisan migrate --force

# Set permissions
echo "Setting permissions..."
sudo chown -R www-data:www-data storage bootstrap/cache
sudo chmod -R 775 storage bootstrap/cache

# Restart services
echo "Restarting PHP-FPM..."
sudo systemctl restart php8.2-fpm

echo ""
echo "=================================="
echo "Deployment completed successfully!"
echo "=================================="
