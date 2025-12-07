@echo off
REM E-Commerce Platform - Quick Start Script for Windows
REM This script helps you get the project running quickly

echo.
echo E-Commerce Platform - Quick Start
echo ====================================
echo.

REM Check if we're in the right directory
if not exist "ecom-backend" (
    echo Error: ecom-backend directory not found
    echo Please run this script from the ECOM root directory
    pause
    exit /b 1
)

if not exist "ecom-frontend" (
    echo Error: ecom-frontend directory not found
    echo Please run this script from the ECOM root directory
    pause
    exit /b 1
)

echo Step 1: Backend Setup
echo ------------------------
cd ecom-backend

REM Check if composer is installed
where composer >nul 2>nul
if %errorlevel% neq 0 (
    echo Error: Composer is not installed
    echo Please install Composer first from https://getcomposer.org
    pause
    exit /b 1
)

REM Install backend dependencies
echo Installing PHP dependencies...
call composer install

REM Copy .env file if it doesn't exist
if not exist ".env" (
    echo Creating .env file...
    copy .env.example .env
    echo.
    echo WARNING: Please configure .env file with your database credentials
    echo.
)

REM Generate app key
echo Generating application key...
call php artisan key:generate

REM Ask about database setup
set /p runMigrations="Do you want to run migrations and seed the database? (y/n): "
if /i "%runMigrations%"=="y" (
    echo Running migrations...
    call php artisan migrate
    echo Seeding database...
    call php artisan db:seed
    echo Database setup complete
)

cd ..

echo.
echo Step 2: Frontend Setup
echo -------------------------
cd ecom-frontend

REM Check if node is installed
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo Error: Node.js is not installed
    echo Please install Node.js first from https://nodejs.org
    pause
    exit /b 1
)

REM Install frontend dependencies
echo Installing Node.js dependencies...
call npm install

REM Copy .env file if it doesn't exist
if not exist ".env.local" (
    echo Creating .env.local file...
    copy .env.example .env.local
    echo.
    echo WARNING: Please configure .env.local with your API URL and Paystack key
    echo.
)

cd ..

echo.
echo Setup Complete!
echo =================
echo.
echo Next Steps:
echo.
echo 1. Configure environment variables:
echo    - Backend: ecom-backend\.env
echo    - Frontend: ecom-frontend\.env.local
echo.
echo 2. Start the backend server:
echo    cd ecom-backend
echo    php artisan serve
echo    Backend will run on http://localhost:8000
echo.
echo 3. Start the frontend server (in a new terminal):
echo    cd ecom-frontend
echo    npm run dev
echo    Frontend will run on http://localhost:3000
echo.
echo 4. Default test credentials:
echo    Admin: admin@ecom.test / password
echo    Customer: customer@ecom.test / password
echo.
echo For more information, see README.md
echo.
echo Happy coding!
echo.
pause
