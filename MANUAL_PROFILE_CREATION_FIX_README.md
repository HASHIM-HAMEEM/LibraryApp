# Manual Profile Creation Fix

## Issue
The manual fallback for profile creation was failing due to restrictive RLS (Row Level Security) policies on the `user_profiles` table. When the automatic trigger failed or when manually creating profiles, users would encounter the error:

```
new row violates row-level security policy for table "user_profiles"
```

## Root Cause
The previous RLS policy for INSERT operations was too restrictive, only allowing users to create their own profile with a strict check that prevented manual creation in certain scenarios.

## Solution
This fix modifies the RLS policy for INSERT operations on the `user_profiles` table to allow:
1. Authenticated users to create profiles (for manual creation)
2. Service role to create profiles (for trigger functions)

## Changes Made
1. Dropped the restrictive "Users can create own profile" policy
2. Created a new "Allow profile creation for authenticated users" policy with more permissive checks

## How to Apply
Run the `manual_profile_creation_fix.sql` script in your Supabase SQL editor.

## Verification
After applying the fix, you should be able to manually create user profiles if needed:

```sql
INSERT INTO public.user_profiles (id, name, email, role, status, is_active)
VALUES (auth.uid(), 'Test User', 'test@example.com', 'student', 'pending', false);
```

## Note
The automatic trigger function should handle profile creation in most cases. This fix is for edge cases where manual creation is needed.
