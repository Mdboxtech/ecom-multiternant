# Testing Checklist - Ratings & Theme Features

## ✅ Pre-Testing Setup

- [x] Backend server running on http://127.0.0.1:8000
- [x] Frontend server running on http://localhost:3001
- [x] Database migrations completed successfully
- [x] Default theme settings loaded (confirmed via API)
- [ ] Admin user account ready (check credentials)
- [ ] Regular user account ready for testing
- [ ] At least 2-3 products in database

---

## 🌟 Product Ratings Testing

### Test 1: View Ratings (Unauthenticated)
- [ ] Navigate to any product page
- [ ] Scroll to ratings section
- [ ] Verify statistics display shows:
  - [ ] Average rating number
  - [ ] Star visualization
  - [ ] Total count
  - [ ] Distribution bar chart (5★, 4★, 3★, 2★, 1★)
- [ ] Verify "Customer Reviews" section exists
- [ ] If no ratings: Verify "No reviews yet" message
- [ ] Verify rating form is hidden (not logged in)

### Test 2: Submit Rating (Authenticated User)
- [ ] Login as regular user
- [ ] Navigate to product page
- [ ] Scroll to ratings section
- [ ] Verify rating form is visible
- [ ] Click on star rating (try 4 stars)
- [ ] Type a review: "Great product! Really satisfied."
- [ ] Click "Submit Rating"
- [ ] Verify success toast appears
- [ ] Verify rating appears in reviews list
- [ ] Verify statistics updated (average, count, distribution)
- [ ] Refresh page - confirm rating persists

### Test 3: Edit Rating
- [ ] On same product (as same user)
- [ ] Find your rating at top of section
- [ ] Verify "Edit" and "Delete" buttons visible
- [ ] Click "Edit"
- [ ] Change rating (e.g., 5 stars)
- [ ] Update review text
- [ ] Click "Update Rating"
- [ ] Verify success message
- [ ] Verify updated rating shows
- [ ] Verify statistics recalculated

### Test 4: Delete Rating
- [ ] Click "Delete" on your rating
- [ ] Verify confirmation dialog appears
- [ ] Confirm deletion
- [ ] Verify success message
- [ ] Verify rating removed from list
- [ ] Verify statistics updated
- [ ] Verify form returns to "Submit Rating" state

### Test 5: Multiple Users Rating Same Product
- [ ] Login as User A, rate product (5 stars)
- [ ] Logout, login as User B, rate same product (3 stars)
- [ ] Logout, login as User C, rate same product (4 stars)
- [ ] Verify:
  - [ ] Average calculated correctly: (5+3+4)/3 = 4.0
  - [ ] Total count shows 3
  - [ ] Distribution shows: 5★(1), 4★(1), 3★(1)
  - [ ] Each user sees only their own Edit/Delete buttons

### Test 6: Pagination
- [ ] If product has many ratings (>10):
  - [ ] Verify only first page loads initially
  - [ ] Verify "Load More Reviews" button appears
  - [ ] Click button
  - [ ] Verify more reviews load
  - [ ] Button disappears when all loaded

### Test 7: Rating Validation
- [ ] Try submitting with 0 stars selected
- [ ] Verify error: "Please select a rating"
- [ ] Select rating, leave review empty
- [ ] Verify submission works (review optional)

### Test 8: Feature Toggle
- [ ] Edit `.env.local`: Set `NEXT_PUBLIC_ENABLE_RATINGS=false`
- [ ] Restart frontend server
- [ ] Navigate to product page
- [ ] Verify ratings section completely hidden
- [ ] Change back to `true`, restart, verify it returns

---

## 🎨 Theme Customization Testing

### Test 1: Access Admin Theme Page
- [ ] Login as admin user
- [ ] Navigate to `/admin` dashboard
- [ ] Verify "Theme Settings" card exists
- [ ] Click on "Theme Settings"
- [ ] Verify redirect to `/admin/theme`
- [ ] Page loads without errors

### Test 2: View Current Settings
- [ ] Verify form loads with current values:
  - [ ] Site Name field populated
  - [ ] Theme Style selected (Solid/Gradient)
  - [ ] Color pickers show current colors
  - [ ] Preview section displays correctly

### Test 3: Try Color Presets
- [ ] Click "Indigo Purple" preset
- [ ] Verify color inputs update to:
  - Primary: #4F46E5
  - Secondary: #9333EA
  - Accent: #10B981
- [ ] Verify preview updates
- [ ] Try "Blue Cyan" preset
- [ ] Verify colors change
- [ ] Try remaining presets
- [ ] Each should update colors instantly in preview

### Test 4: Custom Colors
- [ ] Click primary color picker (color circle)
- [ ] Choose custom color from picker
- [ ] Verify hex input updates
- [ ] Type hex code directly: #FF5733
- [ ] Verify color picker updates
- [ ] Repeat for secondary and accent colors
- [ ] Verify preview reflects all changes

### Test 5: Theme Style Toggle
- [ ] Select "Solid" style
- [ ] Verify preview shows solid primary color
- [ ] Select "Gradient" style
- [ ] Verify preview shows gradient (primary → secondary)
- [ ] Toggle between several times

### Test 6: Save Theme
- [ ] Choose "Pink Purple" preset
- [ ] Update site name to "My Store"
- [ ] Select "Gradient" style
- [ ] Click "Save Changes"
- [ ] Verify success toast: "Theme updated successfully"
- [ ] Verify button shows "Saving..." during save
- [ ] Verify preview updates

### Test 7: Theme Persistence
- [ ] After saving, refresh `/admin/theme` page
- [ ] Verify saved settings persist:
  - [ ] Site name shows "My Store"
  - [ ] Colors match what was saved
  - [ ] Theme style correct
- [ ] Navigate to home page
- [ ] Verify theme applied (check buttons, headers)

### Test 8: Theme Applied Site-Wide
- [ ] With custom theme saved:
- [ ] Check multiple pages:
  - [ ] Home page
  - [ ] Products page
  - [ ] Product detail page
  - [ ] Cart page
  - [ ] Admin dashboard
- [ ] Verify consistent colors throughout
- [ ] Check buttons use primary/accent colors
- [ ] Headers show theme colors

### Test 9: Cross-Browser Test
- [ ] Test in Chrome
- [ ] Test in Firefox
- [ ] Test in Edge
- [ ] Verify color pickers work in all
- [ ] Verify theme applies correctly

### Test 10: Non-Admin Access
- [ ] Login as regular user
- [ ] Try to access `/admin/theme` directly
- [ ] Verify redirect to home page
- [ ] Verify theme settings not visible in any menu

### Test 11: API Testing
```bash
# Get current theme (should work without auth)
curl http://127.0.0.1:8000/api/settings

# Try to update without auth (should fail)
curl -X PUT http://127.0.0.1:8000/api/admin/settings \
  -H "Content-Type: application/json" \
  -d '{"primary_color":"#000000"}'

# Update with admin token (should succeed)
# First get token by logging in, then:
curl -X PUT http://127.0.0.1:8000/api/admin/settings \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"primary_color":"#4F46E5","secondary_color":"#9333EA"}'
```

### Test 12: Color Validation
- [ ] Try entering invalid hex: "notacolor"
- [ ] Try entering too long: "#AABBCCDD"
- [ ] Verify validation prevents save
- [ ] Enter valid colors, verify save works

---

## 🔄 Integration Testing

### Test 1: Wishlist + Ratings
- [ ] Rate a product 5 stars
- [ ] Add same product to wishlist
- [ ] Navigate to `/account/wishlist`
- [ ] Click on product from wishlist
- [ ] Verify your rating shows on product page

### Test 2: Theme + Ratings Display
- [ ] Set theme to very bright colors
- [ ] Check ratings section for readability
- [ ] Verify star icons visible
- [ ] Change to dark theme colors
- [ ] Verify contrast is acceptable

### Test 3: Cart + Theme
- [ ] With custom theme applied
- [ ] Add products to cart
- [ ] Open cart preview in header
- [ ] Verify theme colors used
- [ ] Go to checkout page
- [ ] Verify buttons use theme colors

---

## 🐛 Error Scenarios

### Ratings Errors
- [ ] Test: Backend down, try to load ratings
  - Expected: Error toast, graceful handling
- [ ] Test: Submit rating while offline
  - Expected: Network error message
- [ ] Test: Try to rate same product twice (manually via API)
  - Expected: Updates existing rating (updateOrCreate)

### Theme Errors
- [ ] Test: Backend down, try to save theme
  - Expected: Error toast, changes not lost
- [ ] Test: Invalid color format
  - Expected: Validation error before save
- [ ] Test: Concurrent admin updates (two admins)
  - Expected: Last save wins, cache cleared

---

## 📊 Performance Testing

### Ratings
- [ ] Product with 100+ ratings loads in < 2 seconds
- [ ] Pagination works smoothly
- [ ] Statistics calculation doesn't cause delays
- [ ] Multiple users rating simultaneously works

### Theme
- [ ] Theme loads from cache (< 50ms)
- [ ] Theme change applies immediately
- [ ] No flash of unstyled content on page load
- [ ] Color picker responsive (no lag)

---

## 🎯 Acceptance Criteria

### Ratings Feature Complete When:
- ✅ Users can view ratings without logging in
- ✅ Authenticated users can submit ratings
- ✅ Users can edit/delete own ratings
- ✅ Statistics calculate correctly
- ✅ Pagination works
- ✅ ENV toggle works
- ✅ No security issues (users can't edit others' ratings)

### Theme Feature Complete When:
- ✅ Admin can access theme settings
- ✅ Presets work correctly
- ✅ Custom colors save and apply
- ✅ Changes persist across sessions
- ✅ Theme applies site-wide
- ✅ Non-admins cannot access
- ✅ Cache improves performance

---

## 📝 Testing Notes

**Tester Name**: _________________
**Date**: _________________
**Environment**: Development / Staging / Production

**Issues Found**:
1. 
2. 
3. 

**Suggestions**:
1. 
2. 
3. 

**Overall Status**: ⬜ Passed | ⬜ Failed | ⬜ Needs Review

---

## 🚀 Ready for Production?

Before deploying to production:
- [ ] All tests passed
- [ ] No critical bugs found
- [ ] Performance acceptable
- [ ] Security verified (auth checks, validation)
- [ ] Documentation complete
- [ ] Backup database before migration
- [ ] Test rollback plan
- [ ] Monitor error logs after deployment
