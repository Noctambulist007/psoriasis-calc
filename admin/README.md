# PAC Easy Admin

Admin console for PAC Easy: doctors and their patients, assessments, PDF reports, doctor codes, app release policy, guides, scoring images, comorbidity criteria, promo banners and breaking news.

Next.js 16 (App Router, **static export**) + React 19 + Tailwind v4 + TanStack Query. The look is the **Vela** design system from the LaundryBD admin (monochrome, Poppins, Base UI components): tokens in `src/styles/tokens`, components in `src/components/ui`.

## Run

```bash
npm install
npm run dev      # http://localhost:3002 — uses .env.development.local (local API on :3001)
npm run build    # writes out/ — uses .env.production (https://api.paceasy.xyz)
```

Only `ADMIN` accounts can sign in (the backend's admin routes are `@Roles(ADMIN)`); doctor accounts are refused at sign-in.

> Keep local API URLs in `.env.development.local`, never `.env.local`: Next.js reads `.env.local` for production builds too, which would bake `localhost` into the deployed bundle.

## How it talks to the API

The browser calls the API directly (`src/lib/api.ts`) with the access token from `localStorage`. A 401 triggers one shared refresh (`/auth/refresh`); if that fails, the session is cleared and the browser goes to `/login/?next=…`. Data is cached with TanStack Query: the dashboard payload also carries the doctor list, so Dashboard and Doctors share one request. Lists are filtered, searched and paged in the browser (the API returns whole lists).

## Layouts

- **Desktop:** floating sidebar (collapsible to an icon rail) and top bar with ⌘K search.
- **Tablet:** navigation rail and app bar.
- **Phone:** app bar, bottom navigation with a "More" sheet, the page's main action as a floating button, full-screen side panels, card rows instead of tables, and pull-to-refresh. Installable to the home screen (`manifest.webmanifest`).

## Deploy

`npm run build`, then upload the contents of `out/` (with its hidden `.htaccess`) to `admin.paceasy.xyz`. See `PACEASY_DEPLOYMENT_INSTRUCTIONS.md` §3.
