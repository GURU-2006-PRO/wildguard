# Quick Start Guide - Tadoba Forest Guardian

## ⚡ Get Running in 5 Minutes

### Prerequisites
- Flutter SDK installed
- Android Studio or VS Code
- Git

### Step 1: Clone & Install (1 minute)
```bash
cd c:\Users\tripa\Desktop\app
flutter pub get
```

### Step 2: Run Without Firebase (2 minutes)
For quick testing without Firebase setup:

```bash
flutter run
```

**Note**: Some features require Firebase. See full setup below.

---

## 🔥 Complete Setup with Firebase (15 minutes)

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add Project"
3. Name: "Tadoba Forest Guardian"
4. Enable Google Analytics (optional)
5. Create project

### Step 2: Add Android App
1. Click Android icon
2. Package name: `com.tadoba.forest_guardian`
3. Download `google-services.json`
4. Place in `android/app/`

### Step 3: Add iOS App (Optional)
1. Click iOS icon
2. Bundle ID: `com.tadoba.forestGuardian`
3. Download `GoogleService-Info.plist`
4. Place in `ios/Runner/`

### Step 4: Enable Firebase Services
In Firebase Console:

**Authentication**
- Go to Authentication → Sign-in method
- Enable Email/Password
- Save

**Firestore Database**
- Go to Firestore Database
- Create database
- Start in test mode
- Choose location (closest to you)

**Storage**
- Go to Storage
- Get started
- Start in test mode

**Cloud Messaging**
- Already enabled by default

### Step 5: Get Google Maps API Key
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Enable Maps SDK for Android
3. Enable Maps SDK for iOS
4. Create API key
5. Copy the key

### Step 6: Configure API Key

**Android**: Edit `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

**iOS**: Edit `ios/Runner/AppDelegate.swift`
```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

### Step 7: Run the App
```bash
flutter run
```

---

## 🎯 First Time Usage

### Create Admin Account
1. Launch app
2. Click "Sign Up"
3. Fill details:
   - Name: Your Name
   - Email: admin@test.com
   - Password: test123
   - Account Type: **Forest Official**
4. Click "Create Account"

### Create User Account
1. Sign out
2. Click "Sign Up"
3. Fill details:
   - Name: Test User
   - Email: user@test.com
   - Password: test123
   - Account Type: **Local Resident**
4. Click "Create Account"

---

## 📱 Test Features

### Admin Dashboard
1. Login as admin
2. **Camera Network Tab**:
   - Click "Add Camera" button
   - Enter camera details
   - See it on map
3. **Alert Monitoring Tab**:
   - View alert feed
   - Filter by species/severity
4. **Analytics Tab**:
   - View charts and statistics

### User Dashboard
1. Login as user
2. **Alerts Tab**:
   - See nearby alerts on map
3. **Risk Tab**:
   - View risk predictions
4. **AR Shield Tab**:
   - Preview AR features
5. **SOS Button**:
   - Test emergency system

---

## 🧪 Add Test Data

### Add Sample Camera
```dart
// In camera_map_view.dart, add this camera:
CameraModel(
  id: 'cam_001',
  name: 'North Gate Camera',
  latitude: 20.2333,
  longitude: 79.3333,
  status: 'active',
  batteryLevel: 85,
  detectionAccuracy: 0.92,
  installedAt: DateTime.now(),
)
```

### Add Sample Alert
```dart
// In Firestore Console, add to 'alerts' collection:
{
  "id": "alert_001",
  "species": "Tiger",
  "latitude": 20.2340,
  "longitude": 79.3340,
  "severity": "high",
  "timestamp": Timestamp.now(),
  "confidence": 0.95,
  "verified": true
}
```

---

## 🔧 Troubleshooting

### "Firebase not initialized"
```bash
# Make sure google-services.json is in android/app/
# Rebuild the app
flutter clean
flutter pub get
flutter run
```

### "Maps not showing"
- Verify API key is correct
- Enable billing in Google Cloud Console
- Enable Maps SDK for Android/iOS

### "Build errors"
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### "Permission denied"
- Grant location permission in device settings
- Grant camera permission for AR features

---

## 📚 Next Steps

1. **Read Full Documentation**
   - `README.md` - Overview
   - `SETUP_GUIDE.md` - Detailed setup
   - `FEATURES.md` - Feature list
   - `ARCHITECTURE.md` - Technical details

2. **Customize**
   - Change app name in `pubspec.yaml`
   - Update colors in `app_colors.dart`
   - Add your logo in `assets/images/`

3. **Deploy**
   - Follow `DEPLOYMENT.md`
   - Build release version
   - Submit to app stores

---

## 🎓 Learning Resources

### Flutter
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

### Firebase
- [Firebase Documentation](https://firebase.google.com/docs)
- [Firestore Guide](https://firebase.google.com/docs/firestore)

### Google Maps
- [Maps SDK Documentation](https://developers.google.com/maps/documentation)

---

## 💡 Tips for Competition

1. **Demo Preparation**
   - Add realistic test data
   - Practice demo flow
   - Prepare backup device

2. **Presentation**
   - Highlight unique features
   - Show real-world impact
   - Demonstrate technical excellence

3. **Questions**
   - Be ready to explain architecture
   - Discuss scalability
   - Show code quality

---

## 🆘 Need Help?

- Check `SETUP_GUIDE.md` for detailed instructions
- Review `ARCHITECTURE.md` for technical details
- See `COMPETITION_PRESENTATION.md` for demo tips

---

**You're all set! 🚀**

Start building the future of wildlife conservation! 🐅🌲
