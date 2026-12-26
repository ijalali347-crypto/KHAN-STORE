-- KHAN Shopping Store — run once in Supabase SQL Editor (project: Jalali Tech)
-- KPK first. Commission columns are for shop-owner/admin views only:
-- never select commission_rate in customer-facing queries.

create table if not exists public.khan_shops (
  id bigint generated always as identity primary key,
  owner_id uuid references auth.users(id),
  name text not null,
  area text,
  city text not null default 'KPK',
  phone text,
  commission_rate numeric not null default 8,
  created_at timestamptz default now()
);

create table if not exists public.khan_products (
  id bigint generated always as identity primary key,
  shop_id bigint references public.khan_shops(id),
  owner_id uuid references auth.users(id),
  name text not null check (char_length(name) between 1 and 140),
  category text not null,
  price numeric not null check (price > 0),
  stock int not null default 0,
  shop_name text,
  city text not null default 'KPK',
  photo_url text,
  commission_rate numeric not null default 8,
  active boolean not null default true,
  created_at timestamptz default now()
);

create table if not exists public.khan_orders (
  id bigint generated always as identity primary key,
  order_code text unique not null,
  customer_id uuid references auth.users(id),
  customer_name text not null,
  phone text not null,
  address text not null,
  city text not null default 'KPK',
  total numeric not null,
  items jsonb not null default '[]',
  status text not null default 'received', -- received | packed | dispatched | delivered | cancelled
  delivery_date date default (current_date + 1), -- next-day delivery
  created_at timestamptz default now()
);

alter table public.khan_shops enable row level security;
alter table public.khan_products enable row level security;
alter table public.khan_orders enable row level security;

drop policy if exists "khan shops read" on public.khan_shops;
create policy "khan shops read" on public.khan_shops for select using (true);
drop policy if exists "khan shops own write" on public.khan_shops;
create policy "khan shops own write" on public.khan_shops for all
  using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "khan products read" on public.khan_products;
create policy "khan products read" on public.khan_products for select using (active);
-- MVP demo: allow publish from app before auth is wired. Tighten to owner-only
-- (auth.uid() = owner_id) once Google/mobile login is live.
drop policy if exists "khan products insert" on public.khan_products;
create policy "khan products insert" on public.khan_products for insert with check (true);
drop policy if exists "khan products own update" on public.khan_products;
create policy "khan products own update" on public.khan_products for update
  using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "khan orders insert" on public.khan_orders;
create policy "khan orders insert" on public.khan_orders for insert with check (true);
drop policy if exists "khan orders own read" on public.khan_orders;
create policy "khan orders own read" on public.khan_orders for select
  using (auth.uid() = customer_id);

-- Product photos (app auto-crops square 800x800 before upload)
insert into storage.buckets (id, name, public) values ('khan-products','khan-products',true)
on conflict (id) do nothing;
drop policy if exists "khan product photos read" on storage.objects;
create policy "khan product photos read" on storage.objects for select
  using (bucket_id = 'khan-products');
drop policy if exists "khan product photos upload" on storage.objects;
create policy "khan product photos upload" on storage.objects for insert
  with check (bucket_id = 'khan-products');

-- v5: big/small stores + product reviews + separate shop-owner login
alter table public.khan_shops add column if not exists store_size text not null default 'small'
  check (store_size in ('small','big'));
alter table public.khan_products add column if not exists store_size text not null default 'small'
  check (store_size in ('small','big'));
-- Big stores appear in the customer's "Big Stores" chooser; small-store
-- products fill the random "For You" feed.
create table if not exists public.khan_reviews (
  id bigint generated always as identity primary key,
  product_ref text not null,
  product_id bigint references public.khan_products(id),
  customer_id uuid references auth.users(id),
  customer_name text not null default 'Customer',
  stars int not null check (stars between 1 and 5),
  feedback text not null check (char_length(feedback) between 1 and 1000),
  created_at timestamptz default now()
);
alter table public.khan_reviews enable row level security;
drop policy if exists "khan reviews read" on public.khan_reviews;
create policy "khan reviews read" on public.khan_reviews for select using (true);
drop policy if exists "khan reviews insert" on public.khan_reviews;
create policy "khan reviews insert" on public.khan_reviews for insert with check (true);
-- Shop owners sign up through Supabase Auth with user metadata
-- {role:'shop_owner', shop, owner, phone, store_size}; customers stay separate.

-- v6: order management (cancel / reschedule / edit / return / track)
alter table public.khan_orders add column if not exists delivery_slot text default 'afternoon';
alter table public.khan_orders add column if not exists cancel_reason text;
alter table public.khan_orders add column if not exists return_reason text;
alter table public.khan_orders add column if not exists refund_method text;
-- status values: received | packed | dispatched | delivered | cancelled | return_requested | refunded
-- MVP demo update policy; tighten to customer/owner-only once auth is live.
drop policy if exists "khan orders update" on public.khan_orders;
create policy "khan orders update" on public.khan_orders for update using (true) with check (true);

-- v7: Buyer/Seller Supabase login + app fee 5% from seller + Rs 100 delivery from buyer
-- Auth metadata: buyer {role:'buyer',name,phone}; seller {role:'shop_owner',shop,owner,phone,store_size}
create table if not exists public.khan_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('buyer','shop_owner')),
  name text, phone text, shop_name text,
  store_size text check (store_size in ('small','big')),
  created_at timestamptz default now()
);
alter table public.khan_profiles enable row level security;
drop policy if exists "khan profiles own" on public.khan_profiles;
create policy "khan profiles own" on public.khan_profiles for all
  using (auth.uid() = id) with check (auth.uid() = id);

alter table public.khan_shops alter column commission_rate set default 5;
alter table public.khan_products alter column commission_rate set default 5;
update public.khan_products set commission_rate = 5 where commission_rate <> 5;

alter table public.khan_orders add column if not exists subtotal numeric;
alter table public.khan_orders add column if not exists app_fee numeric;       -- 5% deducted from seller, owner-only view
alter table public.khan_orders add column if not exists delivery_fee numeric default 100; -- paid by buyer
alter table public.khan_orders add column if not exists seller_amount numeric; -- subtotal - app_fee
-- Example: item Rs 2,000 -> app_fee Rs 100 (seller), delivery_fee Rs 100 (buyer),
-- buyer pays Rs 2,100 total, seller receives Rs 1,900.
-- Never select app_fee / seller_amount / commission_rate in buyer-facing queries.

-- Seller can update own products (price/stock/name); demo insert policy stays until
-- every seller has a Supabase login, then drop "khan products insert" demo policy.
drop policy if exists "khan products demo update" on public.khan_products;
create policy "khan products demo update" on public.khan_products for update
  using (true) with check (true);

-- v12: shared catalog + nearest-shop routing
alter table public.khan_products add column if not exists catalog_key text;
alter table public.khan_products add column if not exists area text;
alter table public.khan_shops add column if not exists area text;
alter table public.khan_orders add column if not exists area text;
create index if not exists khan_products_catalog_idx on public.khan_products (catalog_key);
-- Same catalog_key = same product: sellers reuse the first photo, see other
-- sellers' prices + suggested price, and add their own listing in one tap.
-- Orders route each item to the nearest shop (area/city) selling it.

-- v14: KHAN Rider app (linked) — shop packs -> nearby rider -> pickup -> drop
-- Full SQL also in khan-rider repo supabase-setup.sql. Rider fee Rs 100.
create table if not exists public.khan_riders (
  id uuid primary key references auth.users(id) on delete cascade,
  name text, phone text, area text, vehicle text default 'bike',
  online boolean not null default false, created_at timestamptz default now()
);
alter table public.khan_riders enable row level security;
drop policy if exists "khan riders own" on public.khan_riders;
create policy "khan riders own" on public.khan_riders for all
  using (auth.uid() = id) with check (auth.uid() = id);
alter table public.khan_profiles drop constraint if exists khan_profiles_role_check;
alter table public.khan_profiles add constraint khan_profiles_role_check
  check (role in ('buyer','shop_owner','rider'));
alter table public.khan_orders add column if not exists rider_id uuid references auth.users(id);
alter table public.khan_orders add column if not exists rider_name text;
alter table public.khan_orders add column if not exists rider_phone text;
alter table public.khan_orders add column if not exists rider_status text;
alter table public.khan_orders add column if not exists rider_fee numeric default 100;
alter table public.khan_orders add column if not exists pickup_shop text;
alter table public.khan_orders add column if not exists pickup_area text;
alter table public.khan_orders add column if not exists assigned_at timestamptz;
alter table public.khan_orders add column if not exists picked_at timestamptz;
alter table public.khan_orders add column if not exists delivered_at timestamptz;
create index if not exists khan_orders_rider_idx on public.khan_orders (status, rider_status);
drop policy if exists "khan orders rider read" on public.khan_orders;
create policy "khan orders rider read" on public.khan_orders for select using (true);

-- v15 (2026-12-23): rider one-active-booking guarantee (see Khan-rider).
-- Optional for the app (atomic claim works without it); run once.
create unique index if not exists khan_orders_one_active_rider
  on public.khan_orders (rider_phone)
  where rider_status in ('accepted','picked') and rider_phone is not null;

-- v22: seller can delete own listed products from My Products.
-- MVP demo policy (matches demo update above); tighten to
-- auth.uid() = owner_id once every seller login sets owner_id.
drop policy if exists "khan products delete" on public.khan_products;
create policy "khan products delete" on public.khan_products for delete
  using (true);

-- v23: KHAN Admin owner dashboard + online payment placeholder
-- Admin allowlist: insert owner email once, e.g.
-- insert into public.khan_admins(email) values ('YOUR-EMAIL@example.com');
create table if not exists public.khan_admins (
  email text primary key, created_at timestamptz default now());
alter table public.khan_admins enable row level security;
drop policy if exists "khan admins read" on public.khan_admins;
create policy "khan admins read" on public.khan_admins for select using (true);
-- payment_status: 'cod' (rider collects cash) | 'paid_online' (JazzCash/Easypaisa,
-- rider collects NO cash). No online payment is active until merchant accounts
-- + API keys are connected; never put payment secret keys in the app/chat.
alter table public.khan_orders add column if not exists payment_status text not null default 'cod';
alter table public.khan_orders add column if not exists payment_method text;
alter table public.khan_profiles drop constraint if exists khan_profiles_role_check;
alter table public.khan_profiles add constraint khan_profiles_role_check
  check (role in ('buyer','shop_owner','rider','admin'));

-- v32/v9: rider live location (only while order accepted/picked; cleared on delivered)
alter table public.khan_orders add column if not exists rider_lat double precision;
alter table public.khan_orders add column if not exists rider_lng double precision;
alter table public.khan_orders add column if not exists rider_loc_at timestamptz;

-- v34: KHAN Admin (owner) can Hide/Show/Delete ANY product.
-- Live check 2026-12-24: anon update worked, owner-token update failed with
-- "new row violates row-level security policy" (products owner_id is null /
-- another seller, and no admin policy existed). App now retries with anon
-- key for Hide, but Delete + proper owner rights need this snippet once.
-- Run ONLY this v34 block in Supabase SQL Editor (safe to re-run).
drop policy if exists "khan products admin update" on public.khan_products;
create policy "khan products admin update" on public.khan_products
  for update to authenticated
  using (lower(coalesce(auth.jwt()->>'email','')) = 'ijalali347@gmail.com')
  with check (lower(coalesce(auth.jwt()->>'email','')) = 'ijalali347@gmail.com');
drop policy if exists "khan products admin delete" on public.khan_products;
create policy "khan products admin delete" on public.khan_products
  for delete to authenticated
  using (lower(coalesce(auth.jwt()->>'email','')) = 'ijalali347@gmail.com');

-- v35 KHAN Chat: customer<->shop, support, admin sees all (demo policies like rest; tighten RLS before scale)
create table if not exists public.khan_messages(
 id uuid primary key default gen_random_uuid(),
 thread_key text not null, thread_type text not null default 'shop',
 buyer_email text, buyer_name text, shop_name text, seller_email text,
 product_ref text, product_name text, order_code text,
 sender_role text, sender_name text, sender_email text,
 body text default '', audio_url text default '',
 created_at timestamptz not null default now());
create index if not exists khan_messages_thread_idx on public.khan_messages(thread_key,created_at);
alter table public.khan_messages enable row level security;
drop policy if exists "khan messages read" on public.khan_messages;
create policy "khan messages read" on public.khan_messages for select to anon,authenticated using(true);
drop policy if exists "khan messages insert" on public.khan_messages;
create policy "khan messages insert" on public.khan_messages for insert to anon,authenticated with check(true);

-- v39 KHAN multi product photos: up to 5, first is main (photo_url kept for old apps)
alter table public.khan_products add column if not exists photo_urls jsonb not null default '[]'::jsonb;
update public.khan_products set photo_urls=jsonb_build_array(photo_url)
 where photo_url is not null and photo_url<>'' and (photo_urls is null or photo_urls='[]'::jsonb);

-- v46 restaurants
-- KHAN Restaurants v46: run once in Supabase SQL Editor (Jalali Tech)
alter table public.khan_products add column if not exists shop_type text not null default 'shop';
alter table public.khan_products add column if not exists description text;
alter table public.khan_profiles add column if not exists shop_type text;
update public.khan_products set shop_type='restaurant' where category like 'Food%';

-- Barcode: first seller saves, other sellers scan to auto-fill
 alter table public.khan_products add column if not exists barcode text;
create index if not exists khan_products_barcode_idx on public.khan_products(barcode);
create table if not exists public.khan_push_subscriptions (
  id bigint generated always as identity primary key,
  role text not null check (role in ('seller','rider')),
  email text, shop_name text, phone text, area text,
  endpoint text not null unique,
  p256dh text, auth text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.khan_push_subscriptions enable row level security;
drop policy if exists "khan push insert" on public.khan_push_subscriptions;
create policy "khan push insert" on public.khan_push_subscriptions for insert with check (true);
drop policy if exists "khan push update" on public.khan_push_subscriptions;
create policy "khan push update" on public.khan_push_subscriptions for update using (true) with check (true);
-- No public select policy: endpoints stay private. Edge Function uses service role.
-- KHAN Seller delete fix (run once in Supabase -> Jalali Tech -> SQL Editor)
-- Why: live DB had no DELETE policy (delete returned 200 with 0 rows) and
-- read policy active=true blocked PATCH active=false (401 RLS). Internet was fine.
drop policy if exists "khan products delete" on public.khan_products;
create policy "khan products delete" on public.khan_products
  for delete using (true);
-- Allow reading inactive rows so Hide/Delete (active=false) can save;
-- apps filter hidden/deleted products from customers themselves.
drop policy if exists "khan products read" on public.khan_products;
create policy "khan products read" on public.khan_products
  for select using (true);
-- Clean soft-deleted test/old rows permanently (optional but recommended):
delete from public.khan_products where category = '__deleted__';
