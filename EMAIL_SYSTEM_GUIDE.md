# Email System Configuration

## Overview
The email system has been successfully set up with newsletter subscription and order notification features.

## Features Implemented

### 1. Newsletter Subscription System
- Public newsletter subscription endpoint (`/api/newsletter/subscribe`)
- Newsletter unsubscribe endpoint (`/api/newsletter/unsubscribe`)
- Newsletter subscription form in website footer
- Database table: `newsletter_subscribers` with status tracking

### 2. Admin Newsletter Management
- Admin page: `/admin/newsletter`
- View all subscribers (active/unsubscribed)
- Search subscribers by email
- Delete subscribers
- Send newsletters to all active subscribers
- Email composition interface

### 3. Order Status Email Notifications
- Automatic emails sent when order status changes
- Emails sent to customer's registered email address
- Professional HTML email templates
- Status badges and order details included

### 4. Site Settings Enhancement
- WhatsApp number management in theme settings
- Social media links (Facebook, Twitter, Instagram, LinkedIn, YouTube)
- Admin can update these through `/admin/theme` page
- Social links displayed in footer (only if configured)

## Email Configuration

### For Development (Mailtrap)
The system is pre-configured to use Mailtrap for testing. Update these in `.env`:

```env
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=your_mailtrap_username
MAIL_PASSWORD=your_mailtrap_password
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS="noreply@estore.com"
MAIL_FROM_NAME="E-Store"
```

**Getting Mailtrap Credentials:**
1. Sign up at https://mailtrap.io
2. Go to Email Testing → Inboxes
3. Click on your inbox
4. Copy SMTP credentials from the "Integrations" tab

### For Production (Real SMTP)

#### Using Gmail
```env
MAIL_MAILER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your_email@gmail.com
MAIL_PASSWORD=your_app_password
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS="noreply@yourdomain.com"
MAIL_FROM_NAME="E-Store"
```

**Note:** For Gmail, you need to:
1. Enable 2-factor authentication
2. Generate an "App Password" from Google Account settings
3. Use that app password (not your regular password)

#### Using SendGrid
```env
MAIL_MAILER=smtp
MAIL_HOST=smtp.sendgrid.net
MAIL_PORT=587
MAIL_USERNAME=apikey
MAIL_PASSWORD=your_sendgrid_api_key
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS="noreply@yourdomain.com"
MAIL_FROM_NAME="E-Store"
```

#### Using Mailgun
```env
MAIL_MAILER=mailgun
MAILGUN_DOMAIN=your_domain.com
MAILGUN_SECRET=your_mailgun_api_key
MAIL_FROM_ADDRESS="noreply@yourdomain.com"
MAIL_FROM_NAME="E-Store"
```

#### Using AWS SES
```env
MAIL_MAILER=ses
AWS_ACCESS_KEY_ID=your_aws_key
AWS_SECRET_ACCESS_KEY=your_aws_secret
AWS_DEFAULT_REGION=us-east-1
MAIL_FROM_ADDRESS="noreply@yourdomain.com"
MAIL_FROM_NAME="E-Store"
```

## Database Migrations

Run migrations to set up the database tables:
```bash
php artisan migrate
```

This creates:
- `newsletter_subscribers` table (email, status, timestamps)
- Adds WhatsApp number and social media links to `site_settings`

## API Endpoints

### Public Endpoints

**Subscribe to Newsletter**
```
POST /api/newsletter/subscribe
Body: { "email": "user@example.com" }
```

**Unsubscribe from Newsletter**
```
POST /api/newsletter/unsubscribe
Body: { "email": "user@example.com" }
```

### Admin Endpoints (Requires Authentication)

**Get Subscribers List**
```
GET /api/admin/newsletter/subscribers?status=active&page=1&per_page=15&search=user@example.com
```

**Delete Subscriber**
```
DELETE /api/admin/newsletter/subscribers/{id}
```

**Send Newsletter**
```
POST /api/admin/newsletter/send
Body: {
  "subject": "Newsletter Subject",
  "message": "Newsletter content..."
}
```

## Email Templates

Email templates are located in `resources/views/emails/`:

1. **newsletter.blade.php** - Newsletter email template
2. **order-status-changed.blade.php** - Order status notification template

You can customize these templates with your branding, colors, and content.

## Testing Email Functionality

### Test Newsletter Subscription
1. Go to your website footer
2. Enter an email address
3. Click "Subscribe"
4. Check Mailtrap inbox (or your configured email service)

### Test Newsletter Sending
1. Login as admin
2. Go to `/admin/newsletter`
3. Click "Send Newsletter"
4. Enter subject and message
5. Click send
6. Check Mailtrap inbox

### Test Order Status Emails
1. Create an order in the system
2. Go to `/admin/orders`
3. Change the order status
4. Email will be sent automatically to the customer

## WhatsApp & Social Media Configuration

### WhatsApp Number
1. Go to `/admin/theme`
2. Scroll to "WhatsApp Number" section
3. Enter number with country code (e.g., 2348012345678)
4. This number will be used for customer support links

### Social Media Links
1. Go to `/admin/theme`
2. Scroll to "Social Media Links" section
3. Enter URLs for your social media profiles
4. Links will appear in the footer (only if configured)

## Troubleshooting

### Emails Not Sending
1. Check `.env` configuration
2. Verify SMTP credentials
3. Check Laravel logs: `storage/logs/laravel.log`
4. Test mail configuration:
```bash
php artisan tinker
Mail::raw('Test email', function($message) {
    $message->to('test@example.com')->subject('Test');
});
```

### Newsletter Not Appearing in Footer
1. Clear browser cache
2. Check if newsletter component is loaded
3. Verify API connection in browser console

### Order Emails Not Sending
1. Check if order has a user with email
2. Verify Mail configuration
3. Check `storage/logs/laravel.log` for errors

## Production Checklist

Before deploying to production:

- [ ] Update `MAIL_*` settings in `.env` with real SMTP credentials
- [ ] Set `MAIL_FROM_ADDRESS` to your domain email
- [ ] Set `MAIL_FROM_NAME` to your store name
- [ ] Test email sending in production environment
- [ ] Verify SPF and DKIM records for your domain
- [ ] Set up email queue for better performance (optional):
  ```env
  QUEUE_CONNECTION=database  # or redis
  ```
- [ ] Run queue worker:
  ```bash
  php artisan queue:work
  ```

## Queue Configuration (Optional - For High Volume)

For better performance with many emails, use Laravel queues:

1. Update `.env`:
```env
QUEUE_CONNECTION=database
```

2. Create queue table:
```bash
php artisan queue:table
php artisan migrate
```

3. Update email sending to use queues (in controllers):
```php
Mail::to($email)->queue(new Newsletter($subject, $message));
```

4. Run queue worker:
```bash
php artisan queue:work
```

## Support

For issues or questions about the email system:
- Check Laravel Mail documentation: https://laravel.com/docs/10.x/mail
- Check SMTP provider documentation
- Review logs in `storage/logs/laravel.log`
