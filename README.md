# Tadoba Forest Guardian 🐅🌲

**Protecting Wildlife, Empowering Communities**

A revolutionary Flutter application for forest monitoring and wildlife safety system designed for Tadoba National Park and surrounding communities.

## 🎯 Features

### Admin Dashboard (Forest Officials)
- **Live Camera Control & Map Management**: Interactive Google Maps with drag-and-drop camera placement, real-time status monitoring, and bulk operations
- **Real-Time Alert & Hotspot Monitoring**: Animated visualization of wildlife sightings with species-specific icons and advanced filtering
- **Predictive Risk & Analytics**: ML-powered heatmaps predicting wildlife activity with patrol route optimization
- **Emergency & Community Notification**: SOS management system with mass notification capabilities

### User Dashboard (Local Residents)
- **Personalized Alert Map**: Location-aware interface with community intelligence and crowd-sourced sighting reports
- **Early Warning & Risk Prediction**: Intelligent forecasting with weather correlation and seasonal pattern recognition
- **AR Wildlife Shield**: Augmented reality navigation with real-time distance measurements and safe path visualization
- **One-Tap SOS & AI Assistance**: Emergency response system with AI-powered natural language assistant

## 🏗️ Architecture

Built with Clean Architecture principles:
- **Presentation Layer**: Riverpod state management, responsive UI components
- **Domain Layer**: Business logic, use cases, entity models
- **Data Layer**: Firebase integration, local Hive storage, repository pattern

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.24+
- Dart 3.5+
- Firebase account with project setup
- Google Maps API key
- Android Studio / VS Code

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd tadoba_forest_guardian
```

2. Install dependencies
```bash
flutter pub get
```

3. Configure Firebase
- Add `google-services.json` to `android/app/`
- Add `GoogleService-Info.plist` to `ios/Runner/`

4. Add Google Maps API key
- Android: Update `android/app/src/main/AndroidManifest.xml`
- iOS: Update `ios/Runner/AppDelegate.swift`

5. Run code generation
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

6. Run the app
```bash
flutter run
```

## 📱 Supported Platforms
- ✅ Android (API 21+)
- ✅ iOS (13.0+)
- ✅ Web (Progressive Web App)
- ✅ Desktop (Windows, macOS, Linux)

## 🧪 Testing

Run all tests:
```bash
flutter test
```

Run integration tests:
```bash
flutter test integration_test
```

## 📊 Performance Metrics
- App launch time: < 3 seconds
- 60 FPS animations
- Offline-first architecture
- 90%+ code coverage

## 🔐 Security
- End-to-end encryption
- Role-based access control
- Secure authentication with Firebase
- Local data encryption with Hive
- GDPR compliant

## 🌍 Internationalization
Supported languages:
- English
- Hindi (हिंदी)
- Marathi (मराठी)

## 📄 License
This project is licensed for educational and conservation purposes.

## 👥 Team
Developed for wildlife conservation and community safety.

## 🙏 Acknowledgments
- Tadoba National Park authorities
- Local communities
- Conservation organizations
