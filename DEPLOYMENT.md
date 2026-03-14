# Deployment Guide

## 1. Deploy Backend (Render)

1. Push this repo to GitHub.
2. In Render, click **New +** -> **Blueprint**.
3. Select this repo so Render reads [`render.yaml`](render.yaml).
4. Set required environment variables in Render service:
   - `SUPABASE_URL=https://<your-project-ref>.supabase.co`
   - `SUPABASE_KEY=<your-supabase-service-role-key>`
   - `MODEL_SIGNING_KEY=<long-random-secret>`
   - `ALLOW_LEGACY_UNSIGNED_MODELS=false`
   - `CORS_ALLOW_ORIGINS=<comma-separated allowed web origins>`
5. Deploy and wait for green status.
6. Verify:
   - `https://<your-render-service>.onrender.com/health` -> `{"status":"ok","version":"1.0.0"}`

Notes:
- Do not use Supabase publishable key for `SUPABASE_KEY` in backend.
- Backend API base URL for app becomes:
  - `https://<your-render-service>.onrender.com/api/v1`

## 2. Configure Mobile App Runtime

For release builds, pass environment values using `--dart-define`:

```powershell
flutter build apk --release `
  --dart-define=API_URL=https://<your-render-service>.onrender.com/api/v1 `
  --dart-define=SUPABASE_URL=https://<your-project-ref>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<your-supabase-publishable-key>
```

If running locally:

```powershell
flutter run `
  --dart-define=API_URL=https://<your-render-service>.onrender.com/api/v1 `
  --dart-define=SUPABASE_URL=https://<your-project-ref>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<your-supabase-publishable-key>
```

## 3. Install APK on Mobile

1. APK path after build:
   - `build/app/outputs/flutter-apk/app-release.apk`
2. Transfer APK to phone.
3. Install (enable "Install unknown apps" if needed).

## 4. Post-Deploy Smoke Test

1. Log in with a valid Supabase-authenticated user.
2. Open app and wait for context scan.
3. Confirm backend logs show requests to:
   - `/api/v1/process-context`
4. Train model endpoint test (optional):
   - `/api/v1/train-model`

