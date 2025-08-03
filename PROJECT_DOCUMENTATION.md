# Library Management System - Flutter App Documentation

## Overview
This Flutter application is a library management system that allows users to register, login, view their profile, manage subscriptions, generate and scan QR codes for entry/exit tracking, and view visit logs and notifications. The app uses Firebase for authentication and data storage, with Hive for local persistence.

## Data Models

### 1. User Model
Location: `lib/models/user_model.dart`

Fields:
- `id` (String): Unique user identifier
- `name` (String): User's full name
- `email` (String): User's email address
- `phone` (String?): User's phone number (optional)
- `profileImage` (String?): URL to user's profile image (optional)
- `role` (String): User role ('student' or 'admin')
- `status` (String): Account status ('pending', 'verified', 'rejected')
- `createdAt` (DateTime): Account creation timestamp
- `updatedAt` (DateTime): Last update timestamp
- `isActive` (bool): Whether the account is active (default: true)

### 2. UserProfile Model
Location: `lib/models/user_profile_model.dart`

Fields:
- `id` (String): Unique user identifier
- `email` (String): User's email address
- `name` (String): User's full name
- `phone` (String?): User's phone number (optional)
- `role` (String): User role ('student' or 'admin')
- `status` (String): Account status ('pending', 'verified', 'rejected')
- `profilePictureUrl` (String?): URL to user's profile picture (optional)
- `subscriptionStatus` (String): Subscription status ('active', 'expired', 'inactive')
- `subscriptionType` (String?): Subscription plan type ('daily', 'weekly', 'monthly')
- `subscriptionStart` (DateTime?): Subscription start date
- `subscriptionEnd` (DateTime?): Subscription expiry date
- `qrToken` (String?): Unique QR token for entry/exit
- `qrTokenExpiresAt` (DateTime?): QR token expiry timestamp
- `lastQrGeneratedAt` (DateTime?): Last QR code generation timestamp
- `createdAt` (DateTime): Account creation timestamp
- `updatedAt` (DateTime): Last update timestamp
- `isActive` (bool): Whether the account is active (default: true)

Helper Getters:
- `isSubscriptionActive`: Checks if subscription is active and not expired
- `isSubscriptionExpiringSoon`: Checks if subscription expires within 7 days
- `isQrTokenValid`: Validates QR token and checks if not expired
- `isAdmin`: Checks if user has admin role
- `isStudent`: Checks if user has student role
- `isVerified`: Checks if user account is verified
- `isPending`: Checks if user account is pending verification

### 3. Subscription Model
Location: `lib/models/subscription_model.dart`

Fields:
- `id` (String): Unique subscription identifier
- `userId` (String): Associated user identifier
- `planName` (String): Name of the subscription plan
- `planType` (String): Type of subscription ('basic', 'premium', 'student')
- `startDate` (DateTime): Subscription start date
- `expiryDate` (DateTime): Subscription expiry date
- `isActive` (bool): Whether subscription is currently active
- `createdAt` (DateTime): Subscription creation timestamp

Helper Getters:
- `isExpired`: Checks if subscription has expired
- `daysUntilExpiry`: Returns number of days until subscription expires

### 4. Visit Model
Location: `lib/models/visit_model.dart`

Fields:
- `id` (String): Unique visit log identifier
- `entryTime` (DateTime): Time when user entered the library
- `exitTime` (DateTime?): Time when user exited the library (optional)
- `duration` (Duration): Duration of the visit

Helper Getters:
- `isActive`: Checks if visit is still active (no exit time recorded)

### 5. Notification Model
Location: `lib/models/notification_model.dart`

Fields:
- `id` (String): Unique notification identifier
- `userId` (String): Associated user identifier
- `title` (String): Notification title
- `message` (String): Notification message content
- `type` (String): Notification type ('subscription', 'entry', 'announcement')
- `isRead` (bool): Whether notification has been read
- `createdAt` (DateTime): Notification creation timestamp

## Firebase Database Structure

### Collections:

1. **user_profiles**
   - Document ID: User's Firebase UID
   - Fields:
     - `name`: String
     - `email`: String
     - `phone`: String? (optional)
     - `role`: String ('student' or 'admin')
     - `status`: String ('pending', 'verified', 'rejected')
     - `is_active`: Boolean
     - `profile_picture_url`: String? (optional)
     - `subscription_status`: String ('active', 'expired', 'inactive')
     - `subscription_type`: String? ('daily', 'weekly', 'monthly')
     - `subscription_start`: Timestamp?
     - `subscription_end`: Timestamp?
     - `qr_token`: String? (unique QR token)
     - `qr_token_expires_at`: Timestamp? (QR token expiry)
     - `last_qr_generated_at`: Timestamp? (last QR generation time)
     - `created_at`: Timestamp
     - `updated_at`: Timestamp

2. **attendance_logs**
   - Auto-generated document ID
   - Fields:
     - `user_id`: String (associated user)
     - `visit_type`: String ('entry' or 'exit')
     - `timestamp`: Timestamp
     - `scanned_by`: String? (admin who scanned, for exit logs)

3. **notifications**
   - Auto-generated document ID
   - Fields:
     - `user_id`: String (recipient user)
     - `title`: String
     - `message`: String
     - `type`: String ('subscription', 'entry', 'announcement')
     - `is_read`: Boolean
     - `created_at`: Timestamp

## Authentication Features

Location: `lib/services/firebase_service_temp.dart` and `lib/providers/auth_provider_temp.dart`

### Methods:
1. **signUp**
   - Parameters: email, password, name, phone (optional)
   - Creates Firebase Authentication user
   - Creates user profile in Firestore 'user_profiles' collection
   - Returns user credentials

2. **signIn**
   - Parameters: email, password
   - Authenticates user with Firebase Authentication
   - Returns user credentials on success

3. **signOut**
   - Signs out user from Firebase Authentication
   - Clears all local data (SharedPreferences and Hive boxes)

4. **resetPassword**
   - Parameters: email
   - Sends password reset email via Firebase

5. **updatePassword**
   - Parameters: newPassword
   - Updates user's password in Firebase Authentication

### Auth Provider Functionality:
- Manages authentication state (isLoggedIn, currentUser, errorMessage, isLoading)
- Initializes authentication state on app startup
- Loads user data from Firestore
- Handles registration process
- Manages login process with "Remember Me" option
- Handles logout with complete data cleanup
- Provides error handling with user-friendly messages

## Registration Features

Location: `lib/screens/register_screen.dart`

### Process:
1. User fills registration form (name, email, password, phone)
2. Validates form inputs
3. Calls AuthProvider.register() method
4. Shows loading state during registration
5. Displays success/error messages
6. On successful registration, navigates to Dashboard

### Form Validation:
- Name: Required, minimum 2 characters
- Email: Required, valid email format
- Password: Required, minimum 6 characters
- Phone: Optional but validated if provided

## Subscription Features

Location: `lib/providers/subscription_provider.dart` and `lib/screens/subscription_screen.dart`

### Subscription Provider:
- Manages subscription state (status, expiryDate, planName)
- Provides helper getter for expiring soon status
- Updates subscription data
- Fetches subscription status (currently simulated)
- Handles subscription renewal (currently simulated)

### Subscription Screen:
- Displays current subscription information
- Shows subscription status with color coding
- Displays expiry date with warning for expiring soon
- Provides subscription renewal functionality
- Shows subscription payment options

## QR Code Features

Location: `lib/services/qr_service.dart`, `lib/services/firebase_service_temp.dart`, and `lib/screens/qr_screen.dart`

### QR Service:
- Encrypts QR token data before generating QR code
- Decrypts QR token data when scanning
- Generates hash for additional security verification
- Verifies QR hash for authenticity

### Firebase Service QR Methods:
1. **generateQRToken**
   - Parameters: userId
   - Generates unique QR token with 5-minute expiry
   - Updates user profile with new QR token and expiry time
   - Returns generated token

2. **validateQRToken**
   - Parameters: token
   - Queries Firestore for user profile with matching QR token
   - Checks token expiry
   - Returns user data if valid, null if invalid/expired

### QR Screen:
- Two-tab interface (My QR and Scan)
- Generates QR code with encrypted user token
- Provides QR refresh functionality
- Implements QR scanning with mobile camera
- Processes scanned QR codes
- Handles entry/exit logging based on QR data

## Visit Log Features

Location: `lib/providers/visit_provider.dart` and `lib/screens/visit_logs_screen.dart`

### Visit Provider:
- Manages visit logs state (visits, isLoading, errorMessage)
- Loads visits from local Hive storage
- Fetches visits from Firestore (currently simulated with mock data)
- Adds new visits to the list
- Updates existing visits (e.g., adding exit time)

### Visit Logs Screen:
- Displays chronological list of user visits
- Shows entry time, exit time, and duration for each visit
- Provides visual indicators for active visits
- Implements pull-to-refresh functionality
- Shows loading/error states appropriately

## Notification Features

Location: `lib/providers/notification_provider.dart` and `lib/screens/notifications_screen.dart`

### Notification Provider:
- Manages notifications state (notifications, unreadCount)
- Loads notifications from local Hive storage
- Fetches notifications from Firestore (currently simulated)
- Marks individual notifications as read
- Marks all notifications as read
- Adds new notifications to the list

### Notification Types:
- `general`: General app notifications
- `subscription`: Subscription-related notifications
- `entry`: Library entry/exit notifications
- `announcement`: Important announcements

### Notifications Screen:
- Displays list of user notifications
- Shows unread notification count
- Provides visual distinction for unread notifications
- Implements pull-to-refresh functionality
- Shows loading/error states appropriately
- Handles notification marking as read

## Local Data Persistence

The app uses Hive for local data persistence with the following boxes:
1. **userBox**: Stores current user profile and related data
2. **visits**: Stores user visit logs
3. **notifications**: Stores user notifications
4. **settingsBox**: Stores app settings

SharedPreferences is used to store authentication state and user preferences.

## Security Features

1. **QR Code Encryption**: QR tokens are encrypted before being displayed
2. **Token Expiry**: QR tokens expire after 5 minutes for security
3. **Hash Verification**: Additional hash verification for QR codes
4. **Secure Password Storage**: Firebase Authentication handles password security
5. **Data Validation**: Input validation on all forms

## Error Handling

The app implements comprehensive error handling:
- Authentication errors with user-friendly messages
- Network errors with appropriate feedback
- Form validation errors
- Data loading errors
- QR scanning errors
- Firebase operation errors

## Providers Architecture

1. **AuthProvider**: Manages authentication state and operations
2. **UserProvider**: Manages current user profile data
3. **SubscriptionProvider**: Manages subscription information
4. **VisitProvider**: Manages visit logs
5. **NotificationProvider**: Manages notifications
6. **ThemeProvider**: Manages app theme

## Screens

1. **LoginScreen**: User authentication
2. **RegisterScreen**: New user registration
3. **DashboardScreen**: Main app interface with navigation
4. **ProfileScreen**: User profile management
5. **QRScreen**: QR code generation and scanning
6. **SubscriptionScreen**: Subscription management
7. **VisitLogsScreen**: Visit history tracking
8. **NotificationsScreen**: Notification management
9. **ForgotPasswordScreen**: Password reset initiation
10. **ResetPasswordScreen**: Password reset completion
11. **SplashScreen**: App initialization screen
