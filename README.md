# KHAN Shopping Store

Peshawar / KPK first, then Islamabad, Karachi, Lahore.

- Customer mode: browse/search shops, cart, cash-on-delivery order, **at your doorstep within 24 hours** (non-fresh: shoes, cosmetics, clothes, bags, watches, electronics). No same-day/fresh food in phase 1.
- Shop Owner mode: add product with photo (**auto-crop square 800×800**), price, stock. **Commission is visible only to the shop owner**, never to customers.
- Urdu / English UI with RTL.
- Backend: existing Supabase project. Run `supabase-setup.sql` once in the SQL Editor; until then the app runs in demo mode with sample Peshawar products and local orders. After setup, live products load from `khan_products` and orders save to `khan_orders`.
- Login: demo profile for now; Google / mobile OTP via Supabase Auth is the next step, then tighten the demo insert policies to owner-only (noted in the SQL).
- Delivery: courier companies in Pakistan, at the customer's doorstep within 24 hours. Own riders + same-day fresh items later, after customer network grows.
- Cost note: Supabase free tier is enough to start (thousands of users); paid tier (~$25/month) when usage grows.
