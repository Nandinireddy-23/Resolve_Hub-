# ResolveHub Backend 2

Node.js + Express API starter with MySQL connection pooling and Firebase Admin token verification.

## Requirements
- Node.js 22 LTS
- MySQL 8+
- Firebase project (for protected routes)

## Setup
```bash
npm install
```
Copy `.env.example` to `.env` and fill in the MySQL and Firebase settings.

For local development:
```bash
npm run dev
```
API health: `http://localhost:5000/api/health`

## Firebase Admin
Set `FIREBASE_SERVICE_ACCOUNT_BASE64` to the base64-encoded service-account JSON. Do not commit the JSON key or `.env` file.

PowerShell example:
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("service-account.json"))
```
Copy the output into `.env`.

## Notes
- `GET /api/health` is public.
- `GET /api/me` requires `Authorization: Bearer <Firebase ID token>`.
- The database membership/role authorization layer is prepared as a separate middleware module and will be wired into organization-specific routes as those modules are implemented.
- Do not deploy with permissive CORS. Set `FRONTEND_ORIGIN` to the exact deployed frontend origin.
