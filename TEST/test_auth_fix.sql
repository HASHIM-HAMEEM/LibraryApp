-- Test script to verify authentication fixes

-- 1. Check if user_profiles table exists with correct structure
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'user_profiles' 
ORDER BY ordinal_position;

-- 2. Check RLS policies on user_profiles
SELECT polname, polcmd, polqual, polwithcheck
FROM pg_policy p 
JOIN pg_class c ON p.polrelid = c.oid 
WHERE c.relname = 'user_profiles';

-- 3. Check if handle_new_user function exists
SELECT proname, probin, prosecdef
FROM pg_proc 
WHERE proname = 'handle_new_user';

-- 4. Check if trigger exists
SELECT tgname, tgenabled
FROM pg_trigger t
JOIN pg_class c ON t.tgrelid = c.oid
WHERE c.relname = 'users' AND tgname = 'on_auth_user_created';

-- 5. Test manual profile creation (as authenticated user)
-- This should work after applying the RLS fix
/*
INSERT INTO public.user_profiles (id, name, email, role, status, is_active)
VALUES ('test-uuid', 'Test User', 'test@example.com', 'student', 'pending', false);
*/

-- 6. Check if admin can view all profiles
-- First, make sure there's at least one admin user
/*
SELECT id, name, role FROM user_profiles WHERE role = 'admin' LIMIT 5;
*/

-- 7. Test the approve_user function
-- Make sure it exists and works correctly
/*
SELECT proname, proargtypes 
FROM pg_proc 
WHERE proname = 'approve_user';
*/
