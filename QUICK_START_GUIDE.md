# Quick Start Guide - New Features

## 🌟 Product Ratings System

### For Customers

#### Viewing Ratings
1. Go to any product page
2. Scroll down below the "Add to Cart" section
3. You'll see:
   - Overall rating score (e.g., 4.5 ⭐)
   - Total number of ratings
   - Distribution bar chart showing breakdown by stars
   - List of customer reviews

#### Leaving a Rating
1. **Must be logged in** (ratings button only shows for authenticated users)
2. On product page, scroll to ratings section
3. Click on the star rating (1-5 stars)
4. Optionally write a review in the text box
5. Click "Submit Rating"
6. Your rating appears immediately in the list

#### Editing Your Rating
1. Find your existing rating in the ratings section
2. Click "Edit" button
3. Update stars and/or review text
4. Click "Update Rating"

#### Deleting Your Rating
1. Find your existing rating
2. Click "Delete" button
3. Confirm deletion

---

## 🎨 Theme Customization (Admin Only)

### Accessing Theme Settings
1. Login as admin
2. Go to Admin Dashboard (`/admin`)
3. Click on **"Theme Settings"** card
4. You'll be taken to `/admin/theme`

### Customizing Your Theme

#### Option 1: Use Color Presets
- Quick and easy!
- Click any of the 5 preset options:
  - Indigo Purple (default)
  - Blue Cyan
  - Red Orange
  - Green Teal
  - Pink Purple
- Preview shows immediately
- Colors automatically filled in custom pickers

#### Option 2: Custom Colors
1. Use the color picker circles or type hex codes
2. Three colors available:
   - **Primary Color**: Main brand color (buttons, links, headers)
   - **Secondary Color**: Complementary color (gradients, accents)
   - **Accent Color**: Highlight color (success states, CTAs)

#### Choosing Theme Style
- **Solid**: Uses only primary color for backgrounds
- **Gradient**: Blends primary and secondary colors smoothly

#### Preview
- The preview section shows:
  - Large banner with site name
  - Sample "Primary Button"
  - Sample "Accent Button"
- See changes in real-time before saving!

#### Saving Changes
1. Make your color selections
2. Click **"Save Changes"** button
3. Wait for "Theme updated successfully" message
4. Open your store in a new tab to see the new theme
5. Changes apply site-wide immediately!

---

## 🔧 Environment Configuration

### Enabling/Disabling Features

Edit `.env.local` file in your frontend directory:

```env
# Enable ratings feature
NEXT_PUBLIC_ENABLE_RATINGS=true

# Enable wishlist feature  
NEXT_PUBLIC_ENABLE_WISHLIST=true
```

**Set to `false` to disable a feature completely.**

When ratings are disabled:
- Rating sections don't appear on product pages
- Rating APIs are still functional but UI is hidden
- Existing ratings remain in database

---

## 📍 Important URLs

### Customer Pages
- Products: `http://localhost:3001/products`
- Product Detail: `http://localhost:3001/product/[slug]`
- Wishlist: `http://localhost:3001/account/wishlist`
- Addresses: `http://localhost:3001/account/addresses`

### Admin Pages
- Dashboard: `http://localhost:3001/admin`
- Products: `http://localhost:3001/admin/products`
- Orders: `http://localhost:3001/admin/orders`
- Categories: `http://localhost:3001/admin/categories`
- **Theme Settings**: `http://localhost:3001/admin/theme` ⭐ NEW

---

## 🎯 Best Practices

### For Ratings
- Encourage customers to leave detailed reviews
- Respond to negative ratings professionally
- Monitor rating statistics to improve products
- Consider offering incentives for verified reviews (future feature)

### For Theme Customization
- Test theme on multiple devices before finalizing
- Ensure sufficient contrast for accessibility
- Keep brand colors consistent across marketing materials
- Take screenshots of working themes before major changes
- Start with presets, then fine-tune with custom colors

### Color Guidelines
- **Primary**: Should be your main brand color, used most frequently
- **Secondary**: Complements primary, used for variety
- **Accent**: High contrast for important actions/alerts
- Avoid very light colors that may be hard to read
- Test with both gradient and solid modes

---

## ⚡ Troubleshooting

### Ratings Not Showing
1. Check `NEXT_PUBLIC_ENABLE_RATINGS=true` in `.env.local`
2. Restart Next.js dev server after ENV changes
3. Clear browser cache
4. Verify you're logged in (for rating submission)

### Theme Not Updating
1. Hard refresh page (Ctrl+Shift+R or Cmd+Shift+R)
2. Check browser console for errors
3. Verify admin authentication
4. Ensure backend Laravel server is running
5. Check database connection

### Cannot Submit Rating
1. Confirm you're logged in
2. Check you haven't already rated (edit instead)
3. Verify rating is between 1-5 stars
4. Check network tab for API errors

---

## 🚀 Next Steps

After setting up ratings and theme:

1. **Test thoroughly**
   - Rate multiple products
   - Try different user accounts
   - Test theme on mobile devices

2. **Customize your theme**
   - Match your brand colors
   - Choose gradient vs solid based on preference
   - Update site name if needed

3. **Monitor ratings**
   - Check rating statistics regularly
   - Address customer feedback
   - Use insights to improve products

4. **Additional features to explore**
   - Wishlist system (already implemented)
   - Shipping addresses (already implemented)
   - WhatsApp ordering integration
   - Paystack payment processing

---

## 📞 Need Help?

If you encounter issues:
1. Check the console for error messages
2. Verify all migrations ran successfully
3. Ensure both Laravel and Next.js servers are running
4. Review `IMPLEMENTATION_SUMMARY.md` for technical details

---

**Development Server URLs:**
- Frontend: http://localhost:3001
- Backend API: http://127.0.0.1:8000

**Note**: Port 3001 is being used because port 3000 was already in use.
