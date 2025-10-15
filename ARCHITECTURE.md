# Architecture Documentation

## 🏗️ System Architecture

### Overview
Tadoba Forest Guardian follows **Clean Architecture** principles with clear separation of concerns across three main layers:

```
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                     │
│  (UI, Widgets, Pages, State Management with Riverpod)   │
└─────────────────────────────────────────────────────────┘
                          ↓ ↑
┌─────────────────────────────────────────────────────────┐
│                     Domain Layer                         │
│        (Business Logic, Use Cases, Entities)             │
└─────────────────────────────────────────────────────────┘
                          ↓ ↑
┌─────────────────────────────────────────────────────────┐
│                      Data Layer                          │
│   (Repositories, Data Sources, Models, API Clients)      │
└─────────────────────────────────────────────────────────┘
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart          # App-wide constants
│   ├── models/
│   │   ├── user_model.dart             # User data model
│   │   ├── alert_model.dart            # Alert data model
│   │   └── sos_model.dart              # SOS request model
│   ├── services/
│   │   ├── location_service.dart       # GPS & location handling
│   │   └── notification_service.dart   # Push & local notifications
│   ├── theme/
│   │   ├── app_colors.dart             # Color palette
│   │   ├── app_text_styles.dart        # Typography system
│   │   └── app_theme.dart              # Theme configuration
│   └── utils/
│       ├── logger.dart                 # Logging utility
│       ├── validators.dart             # Form validators
│       └── date_time_utils.dart        # Date/time formatting
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart    # Authentication data layer
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   └── signup_page.dart
│   │       ├── providers/
│   │       │   └── auth_provider.dart  # Auth state management
│   │       └── widgets/
│   │           └── auth_text_field.dart
│   │
│   ├── admin/
│   │   ├── data/
│   │   │   └── alert_repository.dart   # Alert management
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── admin_dashboard_page.dart
│   │       └── widgets/
│   │           ├── alert_monitoring_view.dart
│   │           ├── analytics_view.dart
│   │           └── sos_management_view.dart
│   │
│   ├── user/
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── user_dashboard_page.dart
│   │       └── widgets/
│   │           ├── user_alert_map.dart
│   │           ├── risk_prediction_view.dart
│   │           ├── ar_shield_view.dart
│   │           └── sos_button_widget.dart
│   │
│   └── home/
│       └── presentation/
│           └── pages/
│               └── home_page.dart      # Route dispatcher
│
└── main.dart                           # App entry point
```

## 🔄 Data Flow

### Authentication Flow
```
User Input → AuthController → AuthRepository → Firebase Auth
                ↓
         Update AuthState
                ↓
         UI Reacts (Riverpod)
```

### Real-Time Alert Flow
```
Firebase Firestore → Stream → AlertRepository → StreamProvider
                                                      ↓
                                              UI Auto-Updates
```

### SOS Emergency Flow
```
User Tap → Confirmation → Location Service → Firebase
                                    ↓
                          Notification Service
                                    ↓
                    Admin Dashboard + Emergency Contacts
```

## 🎯 State Management Strategy

### Riverpod Providers

**Provider Types Used:**

1. **Provider** - Immutable dependencies
```dart
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});
```

2. **StreamProvider** - Real-time data
```dart
final alertsStreamProvider = StreamProvider<List<AlertModel>>((ref) {
  return ref.watch(alertRepositoryProvider).getAlertsStream();
});
```

3. **FutureProvider** - Async operations
```dart
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  // Fetch user data
});
```

4. **StateNotifierProvider** - Complex state
```dart
final authControllerProvider = 
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.read(authRepositoryProvider));
});
```

## 🗄️ Database Schema

### Firestore Collections

#### users
```json
{
  "id": "string",
  "email": "string",
  "name": "string",
  "role": "admin | user | field_officer",
  "phoneNumber": "string?",
  "village": "string?",
  "emergencyContacts": ["string"],
  "preferredLanguage": "en | hi | mr",
  "notificationsEnabled": "boolean",
  "createdAt": "timestamp",
  "lastLoginAt": "timestamp"
}
```

#### cameras
```json
{
  "id": "string",
  "name": "string",
  "latitude": "number",
  "longitude": "number",
  "status": "active | offline | maintenance",
  "detectionRadius": "number",
  "zone": "string?",
  "batteryLevel": "number",
  "detectionAccuracy": "number",
  "lastActiveAt": "timestamp",
  "installedAt": "timestamp"
}
```

#### alerts
```json
{
  "id": "string",
  "species": "string",
  "latitude": "number",
  "longitude": "number",
  "severity": "low | medium | high | critical",
  "timestamp": "timestamp",
  "cameraId": "string?",
  "imageUrl": "string?",
  "confidence": "number",
  "verified": "boolean",
  "verifiedBy": "string?",
  "reportCount": "number",
  "reportedBy": ["string"]
}
```

#### sos_requests
```json
{
  "id": "string",
  "userId": "string",
  "userName": "string",
  "latitude": "number",
  "longitude": "number",
  "status": "pending | in_progress | resolved | cancelled",
  "timestamp": "timestamp",
  "phoneNumber": "string?",
  "description": "string?",
  "assignedTo": "string?",
  "respondedAt": "timestamp?",
  "resolvedAt": "timestamp?"
}
```

## 🔐 Security Architecture

### Authentication
- Firebase Authentication with email/password
- JWT tokens for API requests
- Role-based access control (RBAC)
- Session management with auto-refresh

### Data Security
- Firestore security rules
- Client-side validation
- Server-side validation (Cloud Functions)
- Encrypted local storage (Hive)

### Network Security
- HTTPS only
- Certificate pinning (production)
- Request/response encryption
- Rate limiting

## 📱 Offline-First Strategy

### Local Storage (Hive)
```dart
// Cache critical data locally
- User profile
- Recent alerts
- Camera locations
- Settings
```

### Sync Strategy
```
1. Read from local cache first
2. Display cached data immediately
3. Fetch from Firebase in background
4. Update cache with new data
5. Notify UI of changes
```

### Conflict Resolution
- Last-write-wins for user data
- Timestamp-based for alerts
- Admin approval for cameras

## 🚀 Performance Optimization

### Rendering Performance
- Virtual scrolling for large lists
- Image lazy loading
- Widget memoization
- Const constructors

### Network Optimization
- Request batching
- Response caching
- Pagination (20 items/page)
- Compression

### Memory Management
- Dispose controllers properly
- Clear image cache periodically
- Limit cached items (100 max)
- Stream subscription cleanup

## 🧪 Testing Strategy

### Unit Tests
```dart
test/
├── core/
│   ├── utils/
│   │   └── validators_test.dart
│   └── services/
│       └── location_service_test.dart
└── features/
    └── auth/
        └── auth_repository_test.dart
```

### Widget Tests
```dart
test/
└── features/
    └── auth/
        └── login_page_test.dart
```

### Integration Tests
```dart
integration_test/
└── app_test.dart
```

## 🔌 External Integrations

### Firebase Services
- **Authentication**: User management
- **Firestore**: Real-time database
- **Storage**: Image/file storage
- **Cloud Messaging**: Push notifications
- **Analytics**: Usage tracking
- **Crashlytics**: Error monitoring

### Google Services
- **Maps SDK**: Interactive maps
- **Places API**: Location search
- **Geocoding API**: Address resolution

### ML Services
- **TensorFlow Lite**: On-device inference
- **ML Kit**: Object detection
- **Custom Models**: Wildlife classification

## 📊 Analytics & Monitoring

### Events Tracked
- User authentication
- Alert creation/viewing
- SOS activation
- Camera operations
- Feature usage

### Performance Metrics
- App launch time
- Screen load time
- API response time
- Error rates
- Crash-free rate

## 🔄 CI/CD Pipeline

### Development Workflow
```
1. Feature branch → Development
2. Pull request → Code review
3. Automated tests → Pass
4. Merge to main → Deploy to staging
5. Manual QA → Approve
6. Deploy to production
```

### Automated Checks
- Linting (flutter analyze)
- Unit tests
- Widget tests
- Build verification
- Security scanning

## 🌐 Scalability Considerations

### Horizontal Scaling
- Stateless architecture
- Cloud Functions for backend
- CDN for static assets
- Load balancing

### Vertical Scaling
- Database indexing
- Query optimization
- Caching layers
- Connection pooling

### Geographic Scaling
- Multi-region deployment
- Edge caching
- Localized data centers
- CDN distribution

## 🔮 Future Architecture Enhancements

### Planned Improvements
1. **Microservices**: Separate backend services
2. **GraphQL**: Efficient data fetching
3. **WebSockets**: Real-time bidirectional communication
4. **Edge Computing**: Process data closer to source
5. **Blockchain**: Immutable conservation records
6. **AI/ML Pipeline**: Automated model training

### Technology Upgrades
- Flutter 4.x when available
- Dart 4.x features
- Firebase Gen 2 Functions
- Advanced ML models
- AR Cloud integration

## 📚 Design Patterns Used

1. **Repository Pattern**: Data abstraction
2. **Provider Pattern**: Dependency injection
3. **Observer Pattern**: State management
4. **Singleton Pattern**: Services
5. **Factory Pattern**: Model creation
6. **Strategy Pattern**: Platform-specific code

## 🎯 Code Quality Standards

### Naming Conventions
- Classes: PascalCase
- Variables: camelCase
- Constants: SCREAMING_SNAKE_CASE
- Files: snake_case.dart

### Code Organization
- Max 300 lines per file
- Single responsibility principle
- DRY (Don't Repeat Yourself)
- SOLID principles

### Documentation
- Public APIs documented
- Complex logic explained
- Architecture decisions recorded
- README for each feature

---

This architecture ensures:
✅ **Maintainability**: Clean separation of concerns
✅ **Scalability**: Modular and extensible
✅ **Testability**: Easy to unit test
✅ **Performance**: Optimized for mobile
✅ **Security**: Multiple layers of protection
