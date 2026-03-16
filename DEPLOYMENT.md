# Deployment Guide

Follow this order exactly: **Supabase -> Render backend -> mobile APK**.

## 1. Supabase First (Required)

1. Open Supabase SQL Editor.
2. For existing projects, run [`supabase_migration_20260316_security_patch.sql`](supabase_migration_20260316_security_patch.sql).
3. For brand-new projects only, run [`supabase_schema.sql`](supabase_schema.sql).
4. Ensure each auth user that will use the app has:
   - a row in `public.users` with matching `auth_uid`
   - `app_metadata.family_id` set to the same family id (security policy requirement)
   - Use [`supabase_bootstrap_examples.sql`](supabase_bootstrap_examples.sql) as a template.

## 2. Deploy Backend to Render

1. Push repository to GitHub.
2. In Render, create service using [`render.yaml`](render.yaml).
3. Set environment variables:
   - `SUPABASE_URL=https://rthrdcnbdeyotulockzl.supabase.co`
   - `SUPABASE_KEY=<your-supabase-service-role-key>`
   - `MODEL_SIGNING_KEY=<long-random-secret>`
   - `ALLOW_LEGACY_UNSIGNED_MODELS=false`
   - `CORS_ALLOW_ORIGINS=<comma-separated allowed web origins>`
4. Deploy and wait until health check is green.
5. Verify:
   - `https://<your-render-service>.onrender.com/health` returns `{"status":"ok","version":"1.0.0"}`

Notes:
- Use service-role key for backend `SUPABASE_KEY`, never the publishable key.
- Backend API base URL is `https://<your-render-service>.onrender.com/api/v1`.

## 3. Build and Install Mobile App Locally

1. Create `android/key.properties` from `android/key.properties.example` and set your keystore values.
2. Build release APK:

```powershell
flutter build apk --release `
  --dart-define=API_URL=https://<your-render-service>.onrender.com/api/v1 `
  --dart-define=SUPABASE_URL=https://rthrdcnbdeyotulockzl.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_h37CEajQoIjKVcp2j47tbA_PYbeGqmA
```

3. Install on phone from:
   - `build/app/outputs/flutter-apk/app-release.apk`

## 4. Smoke Check on Mobile

1. Sign in with a valid Supabase user.
2. Open app and wait for sync/context scan.
3. Confirm Render logs show `/api/v1/process-context`.
4. Optional training call: `/api/v1/train-model`.

