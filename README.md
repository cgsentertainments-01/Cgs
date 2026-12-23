# CGS Entertainments

Next.js 15 (App Router) + React 18 + Supabase competition/event platform with Razorpay payments.

## Setup

```bash
npm install
cp .env.example .env.local   # fill in real Supabase / Razorpay keys
npm run dev                  # http://localhost:3000
npm run build && npm start   # production
```

## Project structure

```
app/                 Routes (App Router). app/api/* = route handlers, app/admin/* = admin panel
components/
  admin/             Admin panel UI (banners/, reports/, sidebar, topbar, guards)
  auth/              User dropdown
  common/            Shared UI (Newsletter, Pagination)
  discover/          Homepage event discovery hub
  events/            Event cards, event form, form-config editor
  guests/            Guests & judges section
  home/              Homepage sections (Hero/BannerCarousel, Categories, Statistics, CTA)
  layout/            Navbar, Footer, MobileNav
  notifications/     User notification bell
  registration/      Participant card
context/             AuthContext (Supabase auth + admin profile)
lib/                 Domain logic (event lifecycle, certificates, QR, Razorpay, stores)
  supabase/          Browser / server / admin / middleware Supabase clients
  supabase.ts        Stateless anonymous client for public reads
services/            Client-side data access helpers
types/               Shared TypeScript types
public/              Static assets (favicon, logo)
supabase/            Database SQL
  migrations/        Dated migrations
  full_schema.sql    Full schema dump
  seed_sample_events.sql  6 demo events + categories (safe to re-run; see header to remove)
  *.sql              Earlier one-off migration / fix scripts (already applied manually)
```

## Sample events

Run `supabase/seed_sample_events.sql` in the Supabase SQL editor. It adds six demo events
(posters in `public/images/events/`) using `ON CONFLICT (slug) DO NOTHING`, so it never
overwrites existing events and can be run repeatedly. Remove them later with:

```sql
DELETE FROM public.events WHERE form_config->'extra'->>'is_sample' = 'true';
```

## Troubleshooting `/api/banners` errors

The route returns the exact cause in its JSON `error` field and the server log:
503 = env vars missing/unreachable Supabase or rejected API key; 500 with code `42703`
= `banners` table is missing columns; `PGRST205` / `42P01` = table missing. Apply the
`banners` section of `supabase/full_schema.sql` for schema problems.

Styling is inline styles plus `styled-jsx` and `app/globals.css` (no Tailwind).
