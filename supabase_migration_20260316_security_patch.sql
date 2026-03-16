-- Non-destructive security patch migration.
-- Apply this in Supabase SQL Editor for existing environments.
-- Safe to run multiple times.

BEGIN;

-- Helper function used by RLS checks.
CREATE OR REPLACE FUNCTION current_user_family_id()
RETURNS TEXT
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT family_id
  FROM users
  WHERE auth_uid = auth.uid()
  LIMIT 1;
$$;

REVOKE ALL ON FUNCTION current_user_family_id() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION current_user_family_id() TO authenticated;

-- Read family binding from JWT metadata, used during first-time row creation.
CREATE OR REPLACE FUNCTION current_user_metadata_family_id()
RETURNS TEXT
LANGUAGE sql
STABLE
AS $$
  SELECT NULLIF(auth.jwt() -> 'app_metadata' ->> 'family_id', '');
$$;

REVOKE ALL ON FUNCTION current_user_metadata_family_id() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION current_user_metadata_family_id() TO authenticated;

DROP POLICY IF EXISTS "families_select" ON families;
CREATE POLICY "families_select" ON families
  FOR SELECT
  USING (id = current_user_family_id());

DROP POLICY IF EXISTS "users_insert_own" ON users;
CREATE POLICY "users_insert_own" ON users
  FOR INSERT
  WITH CHECK (
    auth_uid = auth.uid()
    AND email = COALESCE(auth.jwt() ->> 'email', email)
    AND current_user_metadata_family_id() IS NOT NULL
    AND family_id = current_user_metadata_family_id()
    AND NOT EXISTS (
      SELECT 1
      FROM users existing_user
      WHERE existing_user.auth_uid = auth.uid()
    )
  );

DROP POLICY IF EXISTS "users_update_own" ON users;
CREATE POLICY "users_update_own" ON users
  FOR UPDATE
  USING (
    auth_uid = auth.uid()
    AND family_id = current_user_family_id()
  )
  WITH CHECK (
    auth_uid = auth.uid()
    AND family_id = current_user_family_id()
    AND email = COALESCE(auth.jwt() ->> 'email', email)
  );

CREATE OR REPLACE FUNCTION prevent_users_family_reassignment()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.family_id IS DISTINCT FROM OLD.family_id THEN
    RAISE EXCEPTION 'family_id cannot be changed once assigned';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prevent_users_family_reassignment ON users;
CREATE TRIGGER trg_prevent_users_family_reassignment
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION prevent_users_family_reassignment();

COMMIT;
