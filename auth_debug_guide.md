# Authentication Debug Guide

## Current Status Analysis

Based on the logs, here's what's happening:

### ✅ Working Account: `trashbin2605@gmail.com`
- **Firebase Auth**: ✅ Successfully authenticated
- **User ID**: `KU3pCs9GKjNPSdtiEoSSLDLpOS33`
- **Status**: Login successful

### ❌ Failing Account: `mohsin@gmail.com`
- **Firebase Auth**: ❌ "The supplied auth credential is incorrect, malformed or has expired"
- **Issue**: Either wrong password, account doesn't exist, or account is corrupted

## Debugging Steps

### Step 1: Test with trashbin2605@gmail.com
1. Try logging in with `trashbin2605@gmail.com` and the correct password
2. Check the Flutter logs for these messages:
   ```
   AuthProvider: Attempting login for email: trashbin2605@gmail.com
   AuthProvider: Firebase Auth result: {uid: KU3pCs9GKjNPSdtiEoSSLDLpOS33, email: trashbin2605@gmail.com}
   AuthProvider: Firebase Auth UID: KU3pCs9GKjNPSdtiEoSSLDLpOS33
   FirebaseService: Getting user profile for UID: KU3pCs9GKjNPSdtiEoSSLDLpOS33
   FirebaseService: Document exists: true/false
   ```

### Step 2: Check Firestore Database
1. Go to Firebase Console → Firestore Database
2. Look for collection: `user_profiles`
3. Check if document `KU3pCs9GKjNPSdtiEoSSLDLpOS33` exists
4. Verify the document has these fields:
   - `name`
   - `email`
   - `status` (should be "verified" or "approved")
   - `is_active` (should be true)
   - `role`

### Step 3: Fix mohsin@gmail.com Account
The `mohsin@gmail.com` account has authentication issues. Options:

#### Option A: Reset Password
1. Use the "Forgot Password" feature in your app
2. Check if password reset email is sent
3. Reset password and try again

#### Option B: Check Firebase Auth Console
1. Go to Firebase Console → Authentication → Users
2. Look for `mohsin@gmail.com`
3. Check if account exists and is enabled
4. If it doesn't exist, the user needs to register again

#### Option C: Re-register
1. If account is corrupted, delete it from Firebase Auth console
2. Have user register again with `mohsin@gmail.com`
3. Admin approves the new account

## Expected Behavior After Fixes

### Successful Login Flow:
1. User enters credentials
2. Firebase Auth authenticates user
3. App fetches user profile from Firestore
4. If profile exists and user is approved → Login success
5. If profile missing → "User profile not found. Please contact admin."
6. If user pending → "Your account is pending admin approval."
7. If user rejected → "Your account has been rejected."

### Common Issues and Solutions:

#### Issue: "User profile not found"
- **Cause**: Firebase Auth UID doesn't match Firestore document ID
- **Solution**: Check Firestore collection and ensure document ID matches Auth UID

#### Issue: "Invalid credentials"
- **Cause**: Wrong password or account doesn't exist
- **Solution**: Reset password or re-register

#### Issue: "Account pending approval"
- **Cause**: Admin hasn't approved the user yet
- **Solution**: Admin needs to change user status to "verified" in Firestore

## Testing Instructions

1. **Test with working account** (`trashbin2605@gmail.com`)
2. **Check Flutter logs** for detailed authentication flow
3. **Verify Firestore data** matches the user
4. **Fix mohsin@gmail.com** using one of the options above
5. **Test complete flow** from registration to login

## Next Steps

1. Try logging in with `trashbin2605@gmail.com` first
2. Share the Flutter logs showing the detailed authentication flow
3. Check your Firestore database for the user profile
4. Let me know what you see, and I'll help fix any remaining issues

The authentication system is now properly set up with detailed logging to help identify exactly where issues occur.
