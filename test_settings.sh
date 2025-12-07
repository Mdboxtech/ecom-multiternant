#!/bin/bash

echo "=== Testing Site Settings ==="
echo ""

# Clear cache first
echo "1. Clearing cache..."
cd /c/Users/mdboxtech/Desktop/ECOM/ecom-backend
php artisan cache:clear
echo ""

# Check all settings in database
echo "2. Current settings in database:"
php artisan tinker --execute="
\$settings = \App\Models\SiteSetting::all();
foreach (\$settings as \$setting) {
    echo \$setting->key . ' => ' . \$setting->value . PHP_EOL;
}
"
echo ""

# Test getAll method
echo "3. Testing SiteSetting::getAll() method:"
php artisan tinker --execute="
\$all = \App\Models\SiteSetting::getAll();
echo 'Total settings loaded: ' . count(\$all) . PHP_EOL;
echo 'Settings keys: ' . implode(', ', array_keys(\$all)) . PHP_EOL;
"
echo ""

echo "=== Test Complete ==="
echo ""
echo "All 13 settings should be present:"
echo "- primary_color, secondary_color, accent_color"
echo "- theme_type, site_name"
echo "- logo_url, hero_background_url"
echo "- whatsapp_number"
echo "- facebook_url, twitter_url, instagram_url, linkedin_url, youtube_url"
