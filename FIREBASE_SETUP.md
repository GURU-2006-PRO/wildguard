# Firebase Setup Guide for Tadoba Forest Guardian

## Overview
Your Flutter app is configured to use Firebase, but you need to complete the setup with your actual Firebase project credentials.

## Current Status
✅ **Fixed Issues:**
- Added Google Services plugin to `android/build.gradle.kts`
- Added Google Services plugin to `android/app/build.gradle.kts`
- Created `values.xml` with placeholder Firebase configuration
- Created template files for Firebase configuration

## Required Steps to Complete Setup

### 1. Create a Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or use an existing project
3. Follow the setup wizard

### 2. Add Android App to Firebase Project
1. In Firebase Console, click "Add app" and select Android
2. Enter package name: `com.example.tadoba_forest_guardian`
3. Download the `google-services.json` file
4. Place it in: `android/app/google-services.json`

### 3. Update Configuration Files

#### Option A: Use google-services.json (Recommended)
1. Copy your downloaded `google-services.json` to `android/app/`
2. The values.xml will be automatically populated

#### Option B: Manual Configuration
1. Update `android/app/src/main/res/values/values.xml` with your actual Firebase values:
   - Replace `your-project-id` with your Firebase project ID
   - Replace `your-web-client-id` with your OAuth client ID
   - Replace `AIzaSyYourApiKeyHere` with your API key
   - Replace other placeholder values

2. Create `lib/firebase_options.dart` using the template:
   - Copy `lib/firebase_options_template.dart` to `lib/firebase_options.dart`
   - Update all placeholder values with your actual Firebase configuration

### 4. Update Main App (if using firebase_options.dart)
If you choose Option B, update your `lib/main.dart`:

```dart
import 'firebase_options.dart';

// In main() function, replace:
await Firebase.initializeApp();

// With:
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 5. Enable Firebase Services
In Firebase Console, enable the services your app uses:
- **Authentication** (if using auth features)
- **Firestore Database** (if using database)
- **Storage** (if using file storage)
- **Analytics** (if using analytics)
- **Crashlytics** (if using crash reporting)
- **Cloud Messaging** (if using push notifications)

### 6. Test the Setup
1. Clean and rebuild your project:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. Check for Firebase initialization success in logs

## Security Notes
- ✅ `google-services.json` is already in `.gitignore`
- ✅ `firebase_options.dart` is already in `.gitignore`
- Never commit actual Firebase credentials to version control

## Troubleshooting

### If you still get the same error:
1. Ensure `google-services.json` is in the correct location
2. Verify all values in `values.xml` are correct
3. Clean and rebuild the project
4. Check Firebase project settings match your app configuration

### Common Issues:
- **Package name mismatch**: Ensure Firebase app package name matches `com.example.tadoba_forest_guardian`
- **Missing SHA-1**: Add your debug/release SHA-1 fingerprints in Firebase Console
- **API not enabled**: Enable required APIs in Google Cloud Console

## Next Steps
1. Complete the Firebase setup using one of the options above
2. Test your app to ensure Firebase initializes correctly
3. Configure specific Firebase services as needed for your app features

---
*This guide was generated to resolve the Firebase initialization error in your Tadoba Forest Guardian app.*
