# Tadoba Forest Guardian - Setup Guide

## Prerequisites

1. **Flutter SDK** (3.24 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Firebase Account**
   - Create project at: https://console.firebase.google.com
   - Enable Authentication, Firestore, Storage, Cloud Messaging

3. **Google Maps API Key**
   - Get from: https://console.cloud.google.com
   - Enable Maps SDK for Android and iOS

## Installation Steps

### 1. Clone and Setup

```bash
cd c:\Users\tripa\Desktop\app
flutter pub get
```

### 2. Firebase Configuration

#### Android
1. Download `google-services.json` from Firebase Console
2. Place in `android/app/google-services.json`

#### iOS
1. Download `GoogleService-Info.plist` from Firebase Console
2. Place in `ios/Runner/GoogleService-Info.plist`

### 3. Google Maps Configuration

#### Android
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

#### iOS
Edit `ios/Runner/AppDelegate.swift`:
```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

### 4. Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Run the App

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For Web
flutter run -d chrome
```

## Firebase Setup

### 1. Authentication
- Enable Email/Password authentication
- (Optional) Enable Google Sign-In

### 2. Firestore Database

Create collections:
- `users`
- `cameras`
- `alerts`
- `sos_requests`
- `notifications`

### 3. Storage Rules

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 4. Firestore Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /cameras/{cameraId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /alerts/{alertId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /sos_requests/{sosId} {
      allow read, create: if request.auth != null;
      allow update: if request.auth != null;
    }
  }
}
```

## Testing

### Run Tests
```bash
flutter test
```

### Run Integration Tests
```bash
flutter test integration_test
```

## Building for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Troubleshooting

### Common Issues

1. **Build Runner Errors**
   ```bash
   flutter clean
   flutter pub get
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

2. **Firebase Connection Issues**
   - Verify `google-services.json` and `GoogleService-Info.plist` are in correct locations
   - Check Firebase project configuration

3. **Maps Not Showing**
   - Verify API key is correct
   - Enable required APIs in Google Cloud Console
   - Check billing is enabled

4. **Permission Errors**
   - Ensure all permissions are declared in AndroidManifest.xml
   - Request runtime permissions for location and camera

## Environment Variables

Create `.env` file in root:
```
GOOGLE_MAPS_API_KEY=your_api_key
FIREBASE_API_KEY=your_firebase_key
```

## Performance Optimization

1. Enable code obfuscation for release builds
2. Use ProGuard rules for Android
3. Optimize images and assets
4. Enable caching for network requests
5. Use lazy loading for large lists

## Support

For issues and questions:
- Check documentation
- Review Firebase logs
- Check Flutter logs: `flutter logs`

## License

Educational and conservation purposes only.
