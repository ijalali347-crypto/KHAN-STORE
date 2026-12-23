# KHAN Shopping Store KPK

KPK first, then Islamabad, Karachi, Lahore.

- Customer link: https://ijalali347-crypto.github.io/KHAN-STORE/ — products, buyer login/profile only. No shop-owner login is shown to customers.
- Seller link (give this to shop owners): https://ijalali347-crypto.github.io/KHAN-STORE/seller.html — shop-owner login, add items, total sales, current/scheduled orders. Products publish to the same Supabase and appear in the customer store.
- Customer mode: browse/search shops, cart, cash-on-delivery order, **at your doorstep within 24 hours** (shoes, cosmetics, clothes, bags, watches, electronics). 
- Shop Owner mode: add product with photo (**auto-crop square 800×800**), price, stock. **Commission is visible only to the shop owner**, never to customers.
- Urdu / English UI with RTL.
- Backend: existing Supabase project. Run `supabase-setup.sql` once in the SQL Editor; until then the app runs in demo mode with sample KPK products and local orders. After setup, live products load from `khan_products` and orders save to `khan_orders`.
- Login (v7): separate Buyer and Seller (shop owner) login via Supabase Auth (email + password, role in user metadata). Buyers browse/buy only; sellers publish and update products/prices. Demo session fallback until SQL + email confirmation are done.
- Money (v7): app fee **5%** (Rs 50 per Rs 1,000; Rs 100 per Rs 2,000) deducted from the **seller**, visible only to the shop owner. Delivery charge **Rs 100** paid by the **buyer**. Example Rs 2,000 item: buyer pays Rs 2,100, seller receives Rs 1,900.
- Delivery: courier companies in Pakistan, at the customer's doorstep within 24 hours. Own riders + same-day delivery later, after customer network grows.
- Cost note: Supabase free tier is enough to start (thousands of users); paid tier (~$25/month) when usage grows.
- v8: phone-fit layout (no horizontal overflow, clean logo) + persistent login — Supabase session with refresh token saved on the device, auto-login on reopen, password again only after explicit logout.
- v9: Shopping Store KPK — old city name removed from all visible wording (header, hero, footer, city list now starts with KPK, other KPK cities kept); saved/live data showing the old name is displayed as KPK.
- v10: Install button on mobile when the app is not installed (PWA install prompt when Chrome offers it, manual Android/Huawei/Infinix/iPhone instructions as fallback); banner hides once installed / opened from the home-screen icon.

- v18: customer store and seller page separated. Customer home has no Customer/Shop Owner toggle and no seller login (profile is buyer-only); sellers use the separate `seller.html` link. Buyer/seller persistent login and password reset kept; seller reset emails link back to `seller.html`.
