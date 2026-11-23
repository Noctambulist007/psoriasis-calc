# PAC Easy — cPanel Deployment Guide for `api.paceasy.xyz` & `admin.paceasy.xyz`

This guide explains how to deploy the **Backend API** and **Admin Panel** on your HostSeba cPanel hosting account.

---

## 1. Credentials & Configuration Summary

| Property | Value |
|---|---|
| **cPanel URL** | [https://nova.hostseba.com:2083/](https://nova.hostseba.com:2083/) |
| **Username** | `kernostu` |
| **API Subdomain** | `api.paceasy.xyz` |
| **Admin Subdomain** | `admin.paceasy.xyz` |
| **Database Name** | `kernostu_paceasy_db` |
| **Database User** | `kernostu_paceasy_db_user` |
| **Database Password** | `<set in cPanel; never commit>` |
| **Database URL (URL-encoded)** | `mysql://<DB_USER>:<DB_PASSWORD>@127.0.0.1:3306/kernostu_paceasy_db` |
| **Default Admin Email** | `admin@example.com` |
| **Default Admin Password** | `<set via SEED_ADMIN_PASSWORD>` |

> [!NOTE]
> Special characters `{`, `}`, `]` in the database password are automatically URL-encoded in `.env` as `%7B`, `%7D`, `%5D` so the database driver connects without syntax errors.

---

## 2. Deploying the Backend API (`backend-cpanel.zip`)

### Step 2.1: Import Database via phpMyAdmin
1. Log in to cPanel → click **phpMyAdmin** (under Databases section).
2. On the left sidebar, click `kernostu_paceasy_db`.
3. Click the **Import** tab at the top.
4. Click **Choose File** and select `database.sql` (found inside the workspace or extracted from `backend-cpanel.zip`).
5. Click **Import** at the bottom.
6. All 11 tables and initial seed data (including `admin@example.com` and clinical guides) will be imported immediately.

---

### Step 2.2: Upload & Extract `backend-cpanel.zip`
1. In cPanel, click **File Manager**.
2. Navigate to your home directory (`/home/kernostu/`).
3. You can extract it directly inside `/home/kernostu/api.paceasy.xyz/` (the document root for `api.paceasy.xyz`).
4. Click **Upload** and upload `backend-cpanel.zip`.
5. Right-click `backend-cpanel.zip` → click **Extract**.

---

### Step 2.3: Configure in "Setup Node.js App"
1. In cPanel, go to **Setup Node.js App** (under Software section).
2. If you already created an app with Node 22, change or set **Node.js version**: `20.x` (Recommended — Node 20 LTS is much more memory-stable on CloudLinux than Node 22).
3. Set the fields:
   - **Node.js version**: `20.x` (or `22.x`)
   - **Application mode**: `Production`
   - **Application root**: `api.paceasy.xyz`
   - **Application URL**: `api.paceasy.xyz`
   - **Application startup file**: `start.js`
4. Click **Save** / **Create**.
5. Click **Run NPM Install** (pure-JS `mysql2` driver; no Prisma engine binaries to download). On first boot the TypeORM baseline migration runs once (adds DB defaults + indexes; no data is changed).
6. Click **Restart Application**.

---

### Step 2.4: Verify Backend Health & API Docs
Open your browser and visit:
- **Swagger Documentation**: disabled in production unless `ENABLE_SWAGGER=true` is set in `.env`
- **API Status**: [https://api.paceasy.xyz/api/v1/auth/me](https://api.paceasy.xyz/api/v1/auth/me)

---

## 3. Deploying the Admin Panel (`admin-cpanel.zip`)

### Step 3.1: Upload & Extract `admin-cpanel.zip`
The admin is plain static files (HTML/JS/CSS) served by Apache — no Node.js app is needed for it.
1. In cPanel **File Manager**, open `/home/kernostu/admin.paceasy.xyz/`.
2. **Select all and delete the old files** (the previous antd build left routes such as `patients/`, `guest-sessions/` and `calculator-test/` that no longer exist).
3. Upload `admin-cpanel.zip`, right-click it → **Extract**, then delete the zip.
4. Make sure the hidden `.htaccess` was extracted (File Manager → Settings → *Show hidden files*). It adds HTTPS redirect, security headers and long-term caching for `/_next/static`.

### Step 3.2: Verify Admin Dashboard
Open your browser and visit:
- **Admin Dashboard**: [https://admin.paceasy.xyz](https://admin.paceasy.xyz)
- Log in with:
  - **Email**: `admin@example.com`
  - **Password**: the password set for that account (change it if it is still `admin123`)
  - Admin-panel endpoints require the account's `role` to be `ADMIN` in the `User` table.

---

## 4. Resource Usage & Memory Health Analysis

- **Memory Leak Protection**:
  Node.js runs with `--max-old-space-size=256` (set `NODE_OPTIONS` in `.env` / cPanel). Measured: ~100 MB RSS idle, <200 MB peak under 170 PDF-calculations/s, 4-5 MySQL connections (`DB_POOL_SIZE`).
  On `EADDRINUSE` or an uncaught exception the process exits so Passenger/PM2 restarts a clean one (it no longer drifts to port+1 leaving orphan processes).
- **Process Management**:
  Phusion Passenger manages Node.js processes automatically. When traffic is idle, Passenger suspends excess worker threads.
- **Resource Monitoring**:
  To check live CPU, Memory, and IO metrics in cPanel, go to **Resource Usage** (or **Metrics → CPU and Concurrent Connection Usage**). It should stay green (normal usage < 150 MB RAM).
