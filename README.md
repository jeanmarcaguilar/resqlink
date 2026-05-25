# ResQLink - Emergency Rescue Ecosystem

**Tagline:** Fast Help. Smart Rescue. Real-Time Safety

A complete production-ready emergency rescue ecosystem consisting of a mobile app (Flutter), web admin panel (React.js), and Firebase backend.

## 🚀 Features

### Mobile App (Flutter + Dart)
- **16 Complete Modules** including:
  - Splash Screen with Lottie animations
  - 4-Screen Onboarding with swipe animations
  - Authentication (Email, Google, Facebook, Biometric, Role Selection)
  - Civilian Home Dashboard with real-time safety metrics
  - SOS Emergency System with 5 activation methods
  - Real-Time GPS Tracking with Google Maps
  - AI Emergency Assistant (Chat, Voice, TTS)
  - Disaster Alert System (Weather, Earthquakes, Push Notifications)
  - Emergency Contacts (CRUD, Groups, Live Tracking)
  - Rescue Personnel Dashboard
  - Real-Time Chat & Call (Agora SDK)
  - Offline Emergency Mode (SMS Fallback, Cached Maps)
  - Medical Profile (Blood Type, Allergies, QR Code)
  - Community Report System
  - Notification System (FCM, Custom Sounds)
  - Profile & Settings

### Web Admin Panel (React.js)
- Dashboard with real-time metrics
- Emergency trends visualization with charts
- User management
- Responder management
- Emergency monitoring
- Reports and analytics
- Role-based access control

### Backend (Firebase)
- Firestore with security rules
- Cloud Functions (5+ automated functions)
- FCM for push notifications
- Storage for images and files

## 🎨 Design System

### Color Palette
- **Primary:** #FF6B00 (Orange - urgency, action)
- **Secondary:** #121212 (Dark gray/black)
- **Accent:** #1E88E5 (Blue - links, highlights)
- **Danger:** #FF1744 (Red - SOS, errors, alerts)
- **Success:** #00C853 (Green - safe, confirmed)
- **Warning:** #FFC107 (Yellow - caution)

### Typography
- **Headings:** Poppins
- **Body:** Inter
- **Fallback:** SF Pro Display (iOS)

## 📱 Getting Started

### Prerequisites
- Flutter SDK 3.11.5+
- Node.js 18+
- Firebase account
- Google Maps API key
- Agora App ID (for video calls)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd resqlink
```

2. **Install Flutter dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
   - Create a Firebase project at https://console.firebase.google.com
   - Add Android and iOS apps
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Update `lib/core/constants/firebase_options.dart` with your Firebase config

4. **Add API Keys**
   - Add Google Maps API key to your Firebase project
   - Add Agora App ID for video calls
   - Update configuration files with your credentials

5. **Run the Flutter app**
```bash
flutter run
```

### Web Admin Panel

1. **Navigate to web-admin directory**
```bash
cd web-admin
```

2. **Install dependencies**
```bash
npm install
```

3. **Configure Firebase**
   - Update `src/firebaseConfig.js` with your Firebase web config

4. **Run the development server**
```bash
npm run dev
```

### Firebase Backend

1. **Install Firebase CLI**
```bash
npm install -g firebase-tools
```

2. **Initialize Firebase**
```bash
firebase login
firebase init
```

3. **Deploy Cloud Functions**
```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```

4. **Deploy Firestore Rules**
```bash
firebase deploy --only firestore:rules
```

## 📁 Project Structure

```
resqlink/
├── lib/
│   ├── core/
│   │   ├── constants/          # Colors, spacing, text styles, animations
│   │   ├── theme/              # App themes (light/dark)
│   │   └── utils/              # Utility functions
│   ├── features/               # Feature modules
│   │   ├── splash/             # Splash screen
│   │   ├── onboarding/         # Onboarding screens
│   │   ├── auth/               # Authentication
│   │   ├── home/               # Civilian home dashboard
│   │   ├── sos/                # SOS emergency system
│   │   ├── gps/                # GPS tracking
│   │   ├── ai_assistant/       # AI emergency assistant
│   │   ├── alerts/             # Disaster alerts
│   │   ├── contacts/           # Emergency contacts
│   │   ├── responder/          # Responder dashboard
│   │   ├── offline/            # Offline mode
│   │   ├── medical/            # Medical profile
│   │   ├── reports/            # Community reports
│   │   ├── settings/           # Profile & settings
│   │   └── chat/               # Real-time chat & call
│   ├── models/                 # Data models
│   ├── services/               # Firebase services
│   └── widgets/                # Reusable widgets
├── web-admin/                  # React.js admin panel
│   ├── src/
│   │   ├── components/         # React components
│   │   └── firebaseConfig.js   # Firebase config
│   └── package.json
├── functions/                  # Firebase Cloud Functions
│   ├── index.js                # Functions implementation
│   └── package.json
├── assets/                     # App assets
│   ├── animations/             # Lottie animations
│   ├── images/                 # Images
│   ├── icons/                  # Icons
│   └── fonts/                  # Custom fonts
├── firebase.json               # Firebase configuration
├── firestore.rules             # Firestore security rules
├── storage.rules               # Storage security rules
└── pubspec.yaml               # Flutter dependencies
```

## 🔐 Security

- Firestore security rules implemented
- Role-based access control (Civilian, Responder, Admin)
- Biometric authentication support
- Secure storage with flutter_secure_storage
- Firebase Authentication with social providers

## 🌐 Offline Support

- SMS fallback for emergencies
- Cached maps for offline navigation
- Offline first-aid resources
- Auto-sync when connection restored

## 📊 Cloud Functions

1. **sendSOSNotification** - Notify nearby responders when SOS is triggered
2. **updateEmergencyStatus** - Notify civilians of status changes
3. **createDisasterAlert** - Admin function to create disaster alerts
4. **scheduleDailySafetyReport** - Generate daily safety reports
5. **cleanupOldAlerts** - Automatically deactivate expired alerts
6. **updateUserLastActive** - Track user activity

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 📦 Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web Admin Panel
```bash
cd web-admin
npm run build
```

## 🤝 Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 🆘 Support

For support, email support@resqlink.com or create an issue in the repository.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for the backend services
- Material-UI for React components
- Lottie for animations
- Agora for real-time communication
