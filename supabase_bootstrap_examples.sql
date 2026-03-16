-- Bootstrap examples for existing Supabase projects.
-- Replace placeholder values before running.
-- Run in Supabase SQL Editor with service-role privileges.

-- 1) Create a family (if not already present).
INSERT INTO public.families (id, caregiver_name, caregiver_email)
VALUES ('FAM001', 'Primary Caregiver', 'caregiver@example.com')
ON CONFLICT (id) DO UPDATE
SET caregiver_name = EXCLUDED.caregiver_name,
    caregiver_email = EXCLUDED.caregiver_email;

-- 2) Link an existing auth user to this family in public.users.
--    Choose role: caregiver or child.
INSERT INTO public.users (id, family_id, email, name, role, device_id, auth_uid)
SELECT
  auth_user.id::text,
  'FAM001',
  auth_user.email,
  'Primary Caregiver',
  'caregiver',
  auth_user.id::text || '_mobile',
  auth_user.id
FROM auth.users auth_user
WHERE auth_user.email = 'caregiver@example.com'
ON CONFLICT (auth_uid) DO UPDATE
SET family_id = EXCLUDED.family_id,
    email = EXCLUDED.email,
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    device_id = EXCLUDED.device_id;

-- 3) Mirror family_id in app_metadata for policy checks.
UPDATE auth.users
SET raw_app_meta_data = COALESCE(raw_app_meta_data, '{}'::jsonb) || jsonb_build_object(
  'family_id', 'FAM001',
  'device_id', id::text || '_mobile'
)
WHERE email = 'caregiver@example.com';

