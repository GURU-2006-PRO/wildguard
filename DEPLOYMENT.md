# Deployment Guide - Tadoba Forest Guardian

## Pre-Deployment Checklist

### 1. Code Quality
- [ ] All tests passing
- [ ] No lint warnings
- [ ] Code reviewed
- [ ] Documentation complete
- [ ] Performance optimized

### 2. Firebase Configuration
- [ ] Production Firebase project created
- [ ] Authentication enabled
- [ ] Firestore database configured
- [ ] Storage bucket created
- [ ] Security rules deployed
- [ ] Cloud Functions deployed (if any)

### 3. API Keys
- [ ] Google Maps API key configured
- [ ] Firebase API keys secured
- [ ] Environment variables set
- [ ] API usage limits configured

### 4. Testing
- [ ] Unit tests passing
- [ ] Widget tests passing
- [ ] Integration tests passing
- [ ] Manual testing completed
- [ ] User acceptance testing done

## Android Deployment

### 1. Prepare Release Build

Update `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        applicationId "com.tadoba.forest_guardian"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }

    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
        }
    }
}
```

### 2. Create Keystore

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### 3. Configure Signing

Create `android/key.properties`:
```
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=<path-to-keystore>
```

### 4. Build Release

```bash
# APK
flutter build apk --release

# App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### 5. Google Play Store Submission

1. Create developer account
2. Create app listing
3. Upload app bundle
4. Complete store listing:
   - App name: Tadoba Forest Guardian
   - Short description: Wildlife monitoring and community safety
   - Full description: (See PLAY_STORE_DESCRIPTION.md)
   - Screenshots: Minimum 2, recommended 8
   - Feature graphic: 1024x500
   - App icon: 512x512

## iOS Deployment

### 1. Configure Xcode Project

Open `ios/Runner.xcworkspace` in Xcode:
- Set Bundle Identifier
- Configure signing team
- Set deployment target to iOS 13.0+

### 2. Update Info.plist

Add required permissions:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby wildlife alerts</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>We need your location to send emergency alerts</string>
<key>NSCameraUsageDescription</key>
<string>Camera is needed for AR features</string>
<key>NSMicrophoneUsageDescription</key>
<string>Microphone is needed for emergency recording</string>
```

### 3. Build Release

```bash
flutter build ios --release
```

### 4. App Store Submission

1. Archive in Xcode
2. Upload to App Store Connect
3. Complete app information
4. Submit for review

## Web Deployment

### 1. Build Web Version

```bash
flutter build web --release
```

### 2. Deploy to Firebase Hosting

```bash
firebase init hosting
firebase deploy --only hosting
```

### 3. Configure Custom Domain (Optional)

```bash
firebase hosting:channel:deploy production
```

## Environment-Specific Configuration

### Development
```dart
const bool isProduction = false;
const String apiUrl = 'https://dev-api.tadoba.com';
```

### Production
```dart
const bool isProduction = true;
const String apiUrl = 'https://api.tadoba.com';
```

## Post-Deployment

### 1. Monitoring Setup
- Enable Firebase Crashlytics
- Configure Firebase Analytics
- Set up performance monitoring
- Configure error tracking

### 2. User Feedback
- Enable in-app feedback
- Monitor app reviews
- Track user metrics
- Analyze crash reports

### 3. Maintenance Plan
- Regular security updates
- Bug fix releases
- Feature updates
- Performance optimization

## Rollback Plan

If issues occur:
1. Revert to previous version in stores
2. Fix issues in development
3. Test thoroughly
4. Redeploy fixed version

## Version Management

Use semantic versioning:
- MAJOR.MINOR.PATCH
- Example: 1.0.0 → 1.0.1 (bug fix)
- Example: 1.0.0 → 1.1.0 (new feature)
- Example: 1.0.0 → 2.0.0 (breaking change)

## Security Checklist

- [ ] API keys not hardcoded
- [ ] Sensitive data encrypted
- [ ] HTTPS enforced
- [ ] Authentication secured
- [ ] Data validation implemented
- [ ] Security rules configured
- [ ] ProGuard enabled (Android)
- [ ] Code obfuscation enabled

## Performance Optimization

- [ ] Images optimized
- [ ] Code split and lazy loaded
- [ ] Caching implemented
- [ ] Network requests optimized
- [ ] Database queries optimized
- [ ] App size minimized

## Legal & Compliance

- [ ] Privacy policy published
- [ ] Terms of service published
- [ ] GDPR compliance verified
- [ ] Data retention policy set
- [ ] User consent mechanisms implemented

## Support & Documentation

- [ ] User guide published
- [ ] FAQ created
- [ ] Support email configured
- [ ] Feedback mechanism implemented
- [ ] Update notifications configured
