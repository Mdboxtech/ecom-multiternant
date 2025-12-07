# Production Deployment Guide

## Pre-Deployment Checklist

### Backend (Laravel)
- [ ] All environment variables configured
- [ ] Database credentials secured
- [ ] Paystack production keys configured
- [ ] Webhook URL registered in Paystack
- [ ] CORS domains configured
- [ ] APP_DEBUG=false
- [ ] APP_ENV=production
- [ ] Cache and optimization enabled
- [ ] Queue workers configured
- [ ] Backups configured

### Frontend (Next.js)
- [ ] Environment variables set
- [ ] API URL points to production
- [ ] Paystack public key configured
- [ ] Build succeeds without errors
- [ ] All tests passing
- [ ] Static assets optimized

### Infrastructure
- [ ] SSL certificates configured
- [ ] Domain DNS configured
- [ ] CDN configured (optional)
- [ ] Monitoring tools setup
- [ ] Error tracking configured
- [ ] Log aggregation setup

---

## Option 1: Deploy to DigitalOcean Droplet

### Backend Deployment

#### 1. Create Droplet
```bash
# Use Ubuntu 22.04 LTS
# Minimum: 2GB RAM, 1 CPU, 50GB SSD
```

#### 2. Initial Server Setup
```bash
# SSH into server
ssh root@your-server-ip

# Update system
apt update && apt upgrade -y

# Install required packages
apt install -y nginx mysql-server php8.1-fpm php8.1-mysql php8.1-mbstring \
  php8.1-xml php8.1-bcmath php8.1-curl php8.1-zip unzip git

# Install Composer
curl -sS https://getcomposer.org/installer | php
mv composer.phar /usr/local/bin/composer
```

#### 3. Setup MySQL
```bash
mysql_secure_installation

# Create database
mysql -u root -p
CREATE DATABASE ecom_db;
CREATE USER 'ecom_user'@'localhost' IDENTIFIED BY 'strong_password';
GRANT ALL PRIVILEGES ON ecom_db.* TO 'ecom_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

#### 4. Deploy Laravel App
```bash
# Clone repository
cd /var/www
git clone <your-repo-url> ecom-backend
cd ecom-backend

# Install dependencies
composer install --no-dev --optimize-autoloader

# Setup environment
cp .env.example .env
nano .env
# Configure all production variables

# Generate key
php artisan key:generate

# Run migrations
php artisan migrate --force

# Optimize
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Set permissions
chown -R www-data:www-data /var/www/ecom-backend
chmod -R 775 /var/www/ecom-backend/storage
chmod -R 775 /var/www/ecom-backend/bootstrap/cache
```

#### 5. Configure Nginx
```bash
nano /etc/nginx/sites-available/ecom-backend
```

```nginx
server {
    listen 80;
    server_name api.yourdomain.com;
    root /var/www/ecom-backend/public;

    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-Content-Type-Options "nosniff";

    index index.php;

    charset utf-8;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location = /favicon.ico { access_log off; log_not_found off; }
    location = /robots.txt  { access_log off; log_not_found off; }

    error_page 404 /index.php;

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }
}
```

```bash
# Enable site
ln -s /etc/nginx/sites-available/ecom-backend /etc/nginx/sites-enabled/
nginx -t
systemctl reload nginx
```

#### 6. Setup SSL with Let's Encrypt
```bash
apt install -y certbot python3-certbot-nginx
certbot --nginx -d api.yourdomain.com
```

#### 7. Setup Queue Worker
```bash
nano /etc/supervisor/conf.d/ecom-worker.conf
```

```ini
[program:ecom-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/ecom-backend/artisan queue:work --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=www-data
numprocs=2
redirect_stderr=true
stdout_logfile=/var/www/ecom-backend/storage/logs/worker.log
stopwaitsecs=3600
```

```bash
supervisorctl reread
supervisorctl update
supervisorctl start ecom-worker:*
```

#### 8. Setup Cron Jobs
```bash
crontab -e
```

Add:
```
* * * * * cd /var/www/ecom-backend && php artisan schedule:run >> /dev/null 2>&1
```

### Frontend Deployment (Vercel)

#### 1. Install Vercel CLI
```bash
npm install -g vercel
```

#### 2. Deploy
```bash
cd ecom-frontend

# Login to Vercel
vercel login

# Deploy
vercel --prod
```

#### 3. Configure Environment Variables
In Vercel Dashboard:
- Add `NEXT_PUBLIC_API_URL=https://api.yourdomain.com/api`
- Add `NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY=pk_live_xxxxx`

---

## Option 2: Deploy to AWS

### Backend (AWS EC2 + RDS)

#### 1. Launch EC2 Instance
- AMI: Ubuntu 22.04 LTS
- Instance Type: t3.small (minimum)
- Security Group: Allow HTTP (80), HTTPS (443), SSH (22)

#### 2. Setup RDS Database
- Engine: MySQL 8.0
- Instance Class: db.t3.micro
- Storage: 20GB
- Enable automatic backups

#### 3. Deploy Application
Follow similar steps as DigitalOcean above, but use RDS endpoint for database.

#### 4. Setup S3 for File Storage
```bash
# Install AWS CLI
apt install -y awscli

# Configure Laravel for S3
# In .env:
FILESYSTEM_DISK=s3
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret
AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=your-bucket-name
```

### Frontend (AWS Amplify or S3 + CloudFront)

#### Option A: AWS Amplify
```bash
# Install Amplify CLI
npm install -g @aws-amplify/cli

# Initialize
amplify init

# Deploy
amplify publish
```

#### Option B: S3 + CloudFront
```bash
# Build
npm run build

# Upload to S3
aws s3 sync out/ s3://your-bucket-name/

# Setup CloudFront distribution
# Point to S3 bucket
# Configure custom domain
```

---

## Option 3: Docker Deployment

### Backend Dockerfile
```dockerfile
FROM php:8.1-fpm

WORKDIR /var/www

RUN apt-get update && apt-get install -y \
    git curl libpng-dev libonig-dev libxml2-dev zip unzip

RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

COPY . /var/www

RUN composer install --no-dev --optimize-autoloader

RUN chown -R www-data:www-data /var/www

EXPOSE 9000
CMD ["php-fpm"]
```

### Frontend Dockerfile
```dockerfile
FROM node:18-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM node:18-alpine AS runner
WORKDIR /app

COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

EXPOSE 3000
CMD ["node", "server.js"]
```

### Docker Compose
```yaml
version: '3.8'

services:
  backend:
    build: ./ecom-backend
    ports:
      - "8000:9000"
    environment:
      - DB_HOST=mysql
      - DB_DATABASE=ecom_db
      - DB_USERNAME=root
      - DB_PASSWORD=secret
    depends_on:
      - mysql

  frontend:
    build: ./ecom-frontend
    ports:
      - "3000:3000"
    environment:
      - NEXT_PUBLIC_API_URL=http://backend:8000/api

  mysql:
    image: mysql:8.0
    environment:
      - MYSQL_ROOT_PASSWORD=secret
      - MYSQL_DATABASE=ecom_db
    volumes:
      - mysql_data:/var/lib/mysql

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - backend

volumes:
  mysql_data:
```

---

## Post-Deployment

### 1. Verify Deployment

```bash
# Test backend
curl https://api.yourdomain.com/api/products

# Test frontend
curl https://yourdomain.com
```

### 2. Configure Paystack Webhook

1. Go to Paystack Dashboard
2. Settings → Webhooks
3. Add webhook: `https://api.yourdomain.com/api/webhooks/paystack`
4. Test webhook delivery

### 3. Setup Monitoring

#### Install monitoring tools
```bash
# Install New Relic (example)
# Or use Laravel Telescope for application monitoring

composer require laravel/telescope
php artisan telescope:install
php artisan migrate
```

#### Setup Error Tracking (Sentry)
```bash
composer require sentry/sentry-laravel

# Configure in .env
SENTRY_LARAVEL_DSN=your-dsn
```

### 4. Setup Backups

```bash
# Install Laravel Backup
composer require spatie/laravel-backup

# Configure backup
php artisan vendor:publish --provider="Spatie\Backup\BackupServiceProvider"

# Add to cron
# Daily backup at 2 AM
0 2 * * * cd /var/www/ecom-backend && php artisan backup:run
```

### 5. Setup Log Rotation

```bash
nano /etc/logrotate.d/laravel
```

```
/var/www/ecom-backend/storage/logs/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 0640 www-data www-data
    sharedscripts
}
```

---

## Scaling Considerations

### Database Optimization
- Enable query caching
- Add indexes for frequently queried columns
- Consider read replicas for high traffic

### Application Optimization
- Enable OPcache for PHP
- Use Redis for caching and sessions
- Implement CDN for static assets
- Enable HTTP/2

### Load Balancing
```nginx
upstream backend {
    server backend1.yourdomain.com;
    server backend2.yourdomain.com;
}

server {
    location / {
        proxy_pass http://backend;
    }
}
```

---

## Rollback Procedure

```bash
# Backend rollback
cd /var/www/ecom-backend
git log --oneline
git checkout <previous-commit-hash>
composer install
php artisan migrate:rollback
php artisan cache:clear

# Frontend rollback
# In Vercel: Go to Deployments → Select previous deployment → Promote to Production
```

---

## Maintenance Mode

```bash
# Enable maintenance mode
php artisan down --secret="your-secret-token"

# Access site with secret
# https://yourdomain.com/your-secret-token

# Disable maintenance mode
php artisan up
```

---

## Security Hardening

### 1. Firewall Setup
```bash
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw enable
```

### 2. Fail2ban
```bash
apt install -y fail2ban
systemctl enable fail2ban
systemctl start fail2ban
```

### 3. Regular Updates
```bash
# Setup unattended upgrades
apt install -y unattended-upgrades
dpkg-reconfigure -plow unattended-upgrades
```

---

For issues or questions, contact DevOps team or refer to main README.md
