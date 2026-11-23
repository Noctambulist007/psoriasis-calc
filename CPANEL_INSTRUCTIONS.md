# cPanel Deployment Instructions

This guide provides step-by-step instructions for deploying `backend-cpanel.zip` (NestJS API) and `admin-cpanel.zip` (Next.js Admin Panel) on Namecheap / cPanel hosting.

---

## Zip Files Summary

| Zip File | File Size | Target Location | Description |
|----------|-----------|-----------------|-------------|
| `backend-cpanel.zip` | 3.7 MB | `~/backend/` (outside `public_html`) | NestJS Backend API including compiled `dist/`, Prisma schema, DTOs & assets |
| `admin-cpanel.zip` | 4.5 MB | `~/public_html/admin/` | Next.js Static Export of Admin Dashboard (HTML/CSS/JS) |

---

## 1. Deploying the Backend (`backend-cpanel.zip`)

### Step 1.1: Upload and Extract
1. Open **cPanel File Manager**.
2. Navigate to your root directory (`/home/username/`).
3. Create a folder named `backend` (outside `public_html`).
4. Upload `backend-cpanel.zip` into `~/backend/`.
5. Extract the zip archive (`Right Click` → `Extract`).

### Step 1.2: Database Setup & Configuration
1. Go to **cPanel** → **MySQL Databases**.
2. Create database `webkingdom_psoriasiscalc_db`.
3. Create database user `webkingdom_psoriasiscalc_db_user` and assign **ALL PRIVILEGES**.
4. In cPanel File Manager, create/edit file `~/backend/.env`:
   ```env
   PORT=3000
   DATABASE_URL="mysql://<DB_USER>:<DB_PASSWORD>@127.0.0.1:3306/webkingdom_psoriasiscalc_db"
   JWT_SECRET="<generate-a-long-random-string>"
   JWT_EXPIRES_IN="7d"
   REFRESH_TOKEN_SECRET="<generate-a-different-long-random-string>"
   REFRESH_TOKEN_EXPIRES_IN="30d"
   NODE_ENV="production"
   FRONTEND_URL="https://psoriasiscalc.webkingdom.xyz"
   ```

### Step 1.3: Node.js App Setup in cPanel
1. Go to **cPanel** → **Setup Node.js App** (under Software section).
2. Click **Create Application**.
3. Set fields:
   - **Node.js Version**: `18.LTS` or `20.LTS`
   - **Application Mode**: `Production`
   - **Application Root**: `backend`
   - **Application URL**: `psoriasiscalc.webkingdom.xyz` (or your domain/subdomain)
   - **Application Startup File**: `dist/src/main.js` (or `dist/main.js`)
4. Click **Create**.

### Step 1.4: Install Dependencies & Run Database Schema Sync
1. Open cPanel **Terminal** or SSH into server:
   ```bash
   cd ~/backend
   npm install --production
   npx prisma db push
   npx prisma generate
   ```
2. In cPanel **Setup Node.js App**, click **Restart**.
3. Verify backend at: `https://psoriasiscalc.webkingdom.xyz/api/docs`

---

## 2. Deploying the Admin Panel (`admin-cpanel.zip`)

### Step 2.1: Upload and Extract
1. Open **cPanel File Manager**.
2. Navigate to `public_html/admin/` (create `admin` folder inside `public_html` if it does not exist).
3. Upload `admin-cpanel.zip` into `~/public_html/admin/`.
4. Extract the zip archive (`Right Click` → `Extract`).

### Step 2.2: Verify .htaccess Rules
Ensure `~/public_html/admin/.htaccess` exists with routing rewrite rules:
```apache
<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteBase /admin/
  RewriteCond %{REQUEST_FILENAME} !-f
  RewriteCond %{REQUEST_FILENAME} !-d
  RewriteRule ^ index.html [L]
</IfModule>
```

### Step 2.3: Verify Admin Dashboard
Open browser and navigate to:
`https://psoriasiscalc.kernostudio.com/admin/`

---

## 3. Deployment Checklist

- [x] `backend-cpanel.zip` generated with latest patient mobile number field changes.
- [x] `admin-cpanel.zip` generated with latest patient mobile number field UI changes.
- [ ] Database credentials updated in `~/backend/.env`.
- [ ] Prisma schema synced (`npx prisma db push`).
- [ ] cPanel Node.js app restarted.
