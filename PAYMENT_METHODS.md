# Payment Methods Configuration

This e-commerce platform supports two payment methods that can be configured via environment variables.

## Available Payment Methods

### 1. Paystack (Online Payment)
- **Best for**: Automated payment processing
- **Features**: Instant payment verification, automatic order confirmation
- **Configuration**: Requires Paystack API keys

### 2. WhatsApp Orders
- **Best for**: Manual order processing via WhatsApp
- **Features**: Share order details via WhatsApp, manual order confirmation
- **Configuration**: Requires WhatsApp business number

---

## Configuration

### Environment Variables

Edit your `.env.local` file in the `ecom-frontend` directory:

```env
# Payment Method: 'paystack' or 'whatsapp'
NEXT_PUBLIC_PAYMENT_METHOD=whatsapp

# Paystack Configuration (only needed if PAYMENT_METHOD=paystack)
NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY=pk_test_xxxxx

# WhatsApp Configuration (only needed if PAYMENT_METHOD=whatsapp)
NEXT_PUBLIC_WHATSAPP_NUMBER=2348012345678
NEXT_PUBLIC_BUSINESS_NAME=E-Store
```

---

## Payment Method: Paystack

### Setup
1. Set `NEXT_PUBLIC_PAYMENT_METHOD=paystack`
2. Add your Paystack public key to `NEXT_PUBLIC_PAYSTACK_PUBLIC_KEY`
3. Customers will see "Proceed to Checkout" button
4. Payment is processed automatically via Paystack
5. Orders are marked as "paid" upon successful payment

### User Flow
1. Customer adds items to cart
2. Proceeds to checkout
3. Fills in customer and shipping information
4. Clicks "Pay with Paystack"
5. Paystack payment modal opens
6. Payment is processed
7. Order is automatically confirmed

---

## Payment Method: WhatsApp

### Setup
1. Set `NEXT_PUBLIC_PAYMENT_METHOD=whatsapp`
2. Add your WhatsApp business number to `NEXT_PUBLIC_WHATSAPP_NUMBER` (format: country code + number, e.g., 2348012345678)
3. Set your business name in `NEXT_PUBLIC_BUSINESS_NAME`
4. Customers will see "Order via WhatsApp" button

### User Flow
1. Customer adds items to cart
2. Proceeds to checkout
3. Fills in customer and shipping information
4. Clicks "Share Order via WhatsApp"
5. WhatsApp opens with pre-filled order details
6. Customer sends message to vendor
7. Customer returns to website and clicks "Confirm Order Shared"
8. Order is created with "pending" status
9. Admin confirms delivery and marks order as "completed"

### WhatsApp Message Format
The system automatically generates a formatted message:
```
Hello E-Store! 👋

I would like to place an order:

*Order Details:*
- Product Name x2 (₦5,000)
- Another Product x1 (₦3,000)

*Total: ₦8,000*

*Customer Information:*
Name: John Doe
Email: john@example.com
Phone: 08012345678

*Delivery Address:*
123 Main Street
Lagos, Lagos State

Please confirm my order. Thank you!
```

### Admin Order Management
1. Admin receives order via WhatsApp from customer
2. Admin views order in admin dashboard (status: "pending")
3. After delivery confirmation, admin marks order as "completed"
4. Customer can view order status in their account

---

## Switching Between Methods

To switch payment methods, simply update the `.env.local` file and restart the development server:

```bash
# Switch to WhatsApp
NEXT_PUBLIC_PAYMENT_METHOD=whatsapp

# OR switch to Paystack
NEXT_PUBLIC_PAYMENT_METHOD=paystack
```

Then restart:
```bash
npm run dev
```

---

## Recommendation

- **Use Paystack** if you want automated payment processing and instant order confirmation
- **Use WhatsApp** if you prefer manual order verification and want direct customer communication

You can switch between methods anytime without code changes!
