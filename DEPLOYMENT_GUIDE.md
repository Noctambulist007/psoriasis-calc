# Psoriasis Calc — Production Deployment Guide (Namecheap cPanel)

This guide covers deploying the Psoriasis Calc application on Namecheap shared hosting using cPanel's Node.js feature.

---

## Project Structure

| Component | Domain | Type | Zip File |
|-----------|--------|------|----------|
| Backend API | `psoriasiscalc.webkingdom.xyz` | NestJS Node.js | `backend-cpanel.zip` (3.7 MB) |
| Frontend | `psoriasiscalc.kernostudio.com` | Next.js Node.js | `frontend-cpanel.zip` (6.2 MB) |
| Admin Panel | `psoriasiscalc.kernostudio.com/admin` | Next.js Static Export | `admin-cpanel.zip` (1.3 MB) |

---

## 1. Domain & DNS Setup

1. Log into your **Domain Registrar** (e.g., Namecheap, Cloudflare, GoDaddy).
2. Point your domains/subdomains to your cPanel server's IP address:
   - `psoriasiscalc.webkingdom.xyz` → your server IP
   - `psoriasiscalc.kernostudio.com` → your server IP
3. **MySQL database** created in cPanel
4. **SSH access** enabled (optional, helpful for debugging)

---

## Step 1: Create MySQL Database

1. Log in to **cPanel** → **Databases** → **MySQL Databases**
2. Create a database named `webkingdom_psoriasiscalc_db`
3. Create a database user `webkingdom_psoriasiscalc_db_user`
4. Add the user to the database with **ALL PRIVILEGES**
5. Note the credentials for Step 2b

---

## Step 2: Deploy the Backend (API)

### 2a. Upload Backend Files

1. In cPanel, open **File Manager**
2. Navigate to your home directory (`/home/username/`)
3. Create a folder named `backend` (outside `public_html`)
4. Upload `backend-cpanel.zip` to this folder
5. Extract the zip: right-click → **Extract**

The backend directory structure should be:
```
~/backend/
├── dist/           (compiled NestJS JS)
│   └── src/
│       └── main.js
├── prisma/         (schema + migrations)
│   ├── schema.prisma
│   └── migrations/
├── res/            (static HTML + assets)
├── package.json
├── package-lock.json
├── .env.example
├── tsconfig.json
├── nest-cli.json
└── README.md
```

### 2b. Configure Environment Variables

1. In cPanel **File Manager**, create/edit `~/backend/.env`
2. Add the following:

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

3. Note: The `@` in the password must be URL-encoded as `%40` in the `DATABASE_URL`.

### 2c. Install Dependencies

1. In cPanel, open **Terminal** (or use SSH)
2. Navigate to the backend directory:
   ```bash
   cd ~/backend
   ```
3. Run:
   ```bash
   npm install --production
   ```
4. This installs all production dependencies into `node_modules/`

### 2d. Set Up Node.js App in cPanel

1. In cPanel, find **Setup Node.js App** (under "Software" section)
2. Click **Create Application**
3. Configure:
   - **Application Root**: `~/backend`
   - **Application URL**: `psoriasiscalc.webkingdom.xyz`
   - **Application Startup File**: `dist/main.js`
   - **Node.js version**: `18.LTS` or `20.LTS` (match your local version)
   - **Application App Port**: Leave as auto-assigned (cPanel will set a port)
4. Click **Create**
5. After creation, cPanel sets up a reverse proxy from the subdomain to the Node.js port

### 2e. Run Database Migrations

In the terminal:
```bash
cd ~/backend
npx prisma migrate deploy
npx prisma generate
```

This applies all migrations and generates the Prisma client for production.

### 2f. Start the Backend

In cPanel's **Setup Node.js App** page, find your backend app and click **Restart** (or **Start**).

### 2g. Verify Backend

Visit `https://psoriasiscalc.webkingdom.xyz/api/docs` — you should see the Swagger API documentation.

---

## Step 3: Deploy the Frontend

### 3a. Upload Frontend Files

1. In cPanel **File Manager**, navigate to `~/frontend` (create if doesn't exist)
2. Upload `frontend-cpanel.zip`
3. Extract the zip

The frontend directory structure should be:
```
~/frontend/
├── .next/          (pre-built SSR output)
├── public/         (static assets)
├── src/            (source code)
├── server.js       (cPanel startup file)
├── next.config.js
├── package.json
├── package-lock.json
├── tsconfig.json
├── .env.production
└── next-env.d.ts
```

### 3b. Configure Environment Variables

Edit or create `~/frontend/.env.production`:
```env
NEXT_PUBLIC_API_URL=https://psoriasiscalc.webkingdom.xyz/api/v1
NEXT_PUBLIC_BACKEND_URL=https://psoriasiscalc.webkingdom.xyz
```

### 3c. Install Dependencies

In terminal:
```bash
cd ~/frontend
npm install --production=false
```

Note: `--production=false` ensures dev dependencies (TypeScript, Next.js build tools) are installed for the build step. After the first successful build, you can switch to `--production` for subsequent `npm install` calls.

### 3d. Set Up Node.js App in cPanel

1. In cPanel **Setup Node.js App**, click **Create Application**
2. Configure:
   - **Application Root**: `~/frontend`
   - **Application URL**: `psoriasiscalc.kernostudio.com`
   - **Application Startup File**: `server.js`
   - **Node.js version**: same as backend (18 or 20 LTS)
   - **Application App Port**: leave auto-assigned
3. Click **Create**

### 3e. Start the Frontend

Click **Start** or **Restart** in the cPanel Node.js app interface.

### 3f. Verify Frontend

Visit `https://psoriasiscalc.kernostudio.com` — you should see the Psoriasis Calc frontend.

---

## Step 4: Deploy the Admin Panel (Static)

The admin panel is a static Next.js export — no Node.js needed.

### 4a. Upload Admin Files

1. In cPanel **File Manager**, navigate to `~/public_html/admin/` (create if needed)
2. Upload `admin-cpanel.zip`
3. Extract to `~/public_html/admin/`

### 4b. Configure Admin API URL

Edit `~/public_html/admin/.env.production` if needed:
```env
NEXT_PUBLIC_API_URL=https://psoriasiscalc.webkingdom.xyz/api/v1
```

### 4c. Verify Admin

Visit `https://psoriasiscalc.kernostudio.com/admin/` — you should see the admin dashboard.

---

## Step 5: Configure DNS on Namecheap

### 5a. Subdomain for API

1. Go to **Namecheap Dashboard** → **Domain List** → Manage `webkingdom.xyz`
2. Navigate to **Advanced DNS**
3. Add a **Host Record**:
   - Type: **A Record** (or CNAME)
   - Host: `psoriasiscalc`
   - Value: your server IP
   - TTL: 300

### 5b. Main Domain / Frontend

This should already point to your hosting server IP. If not:
- Type: **A Record**
- Host: `@`
- Value: your server IP
- TTL: 300

### 5c. Wait for DNS Propagation

DNS changes can take 5–30 minutes to propagate globally.

---

## Step 6: Configure SSL (HTTPS)

### 6a. Auto SSL (FREE)

1. In cPanel, find **SSL/TLS** → **AutoSSL**
2. Enable AutoSSL for your domains
3. cPanel (via Let's Encrypt) will automatically issue free SSL certificates for:
   - `psoriasiscalc.kernostudio.com`
   - `psoriasiscalc.webkingdom.xyz`

### 6b. Force HTTPS Redirect

In cPanel **File Manager**, edit the `.htaccess` file in `~/public_html/`:
```apache
RewriteEngine On
RewriteCond %{HTTPS} off
RewriteRule ^(.*)$ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
```

---

## Step 7: Common Management Tasks

### Restart an App
cPanel → **Setup Node.js App** → find app → click **Restart**

### View Logs
cPanel → **Setup Node.js App** → find app → **Logs** tab

### Update Environment Variables
cPanel → **File Manager** → edit `.env` file → restart app

### Run Database Migrations (after schema changes)
```bash
cd ~/backend
npx prisma migrate deploy
```

### Update Frontend After Changes
1. Rebuild locally: `cd frontend && npm run build`
2. Re-upload `frontend-cpanel.zip`
3. Extract, replacing files
4. Restart the Node.js app

---

### Backend Auto-Shutdown Issue (Runs for 1/2 to 1-2 Hours then Turns Off)

If running the backend manually via terminal/script, it will automatically shut off after 30–120 minutes due to:
1. **SSH Terminal Disconnect (`SIGHUP` signal)** when the terminal session drops or times out.
2. **CloudLinux LVE OOM Killer** when Node's default memory allocation exceeds the cPanel RAM limit (512 MB).
3. **Phusion Passenger Idle Sleep Mode** when no HTTP traffic arrives for 5–15 minutes.

#### ✅ Solution 1: Run standard background daemon via script (Recommended for manual running)
Run the backend completely detached from SSH terminal sessions so it stays active 24/7:
```bash
cd ~/backend
./run-backend.sh start
```
- **Check Status**: `./run-backend.sh status`
- **View Logs**: `cat ~/backend/backend.log`
- **Stop Server**: `./run-backend.sh stop`
- **Restart Server**: `./run-backend.sh restart`

#### ✅ Solution 2: Run via PM2 Process Manager
If PM2 is installed on your server:
```bash
cd ~/backend
npx pm2 start ecosystem.config.js
npx pm2 save
```

#### ✅ Solution 3: Add cPanel Keep-Alive Cron Job (Prevents Passenger Sleep)
In cPanel → **Cron Jobs**, add a cron job running every 5 minutes:
```bash
*/5 * * * * curl -s https://psoriasiscalc.webkingdom.xyz/api/v1 > /dev/null
```

### Backend returns 502/503 (Service Unavailable)
- **Idle Timeout (Sleep Mode)**: cPanel Phusion Passenger puts idle applications to sleep after ~5 minutes of no web traffic. Set up the keep-alive cron job above.
- **PORT Collision**: In `.env`, remove `PORT=3000` or ensure `main.ts` uses `process.env.PORT || ...`.
- **LVE Memory Limit (OOM)**: Handled automatically by `start.js` (`--max-old-space-size=384`).
- **Check Error Logs**: In cPanel Terminal/SSH, run: `./run-backend.sh status` or `cat ~/backend/backend.log`.

### Frontend shows "Cannot GET /"
- Verify `server.js` is executable and correct
- Check that `.next` build output exists in `~/frontend/`
- Restart the Node.js app

### API calls from frontend fail (CORS)
- Verify `FRONTEND_URL` in `~/backend/.env` matches the frontend domain
- Restart the backend app after `.env` changes

### Frontend can't reach backend API
- Verify `NEXT_PUBLIC_API_URL` in frontend `.env.production` is correct
- Ensure the frontend URL uses `https://` not `http://`

### Database connection errors
- Verify `DATABASE_URL` format: `mysql://user:password@127.0.0.1:3306/dbname`
- Ensure the MySQL user has access from `localhost`
- Run `mysql -u DB_USER -p -e "USE DB_NAME"` to test connectivity

---

## File Summary

| File | Purpose |
|------|---------|
| `backend-cpanel.zip` | Backend (NestJS) — upload to `~/backend/` |
| `frontend-cpanel.zip` | Frontend (Next.js) — upload to `~/frontend/` |
| `admin-cpanel.zip` | Admin panel static files — upload to `~/public_html/admin/` |
| `DEPLOYMENT_GUIDE.md` | This file |
| Backend `~/backend/.env` | Production environment (create after upload) |
| Frontend `~/frontend/.env.production` | Production API URL (create after upload) |

---

## Security Notes

- Never commit `.env` files with real credentials to version control
- Use strong, unique `JWT_SECRET` and `REFRESH_TOKEN_SECRET` values
- Change default passwords immediately after setup
- Keep `node_modules` out of git repos (it's generated by `npm install`)
- Regularly backup the MySQL database via cPanel → **Backup**
- Set file permissions: `644` for files, `755` for directories
