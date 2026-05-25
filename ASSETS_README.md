# ResQLink Assets

This document lists all the assets needed for the ResQLink application.

## Lottie Animations

Place the following Lottie JSON files in `assets/animations/`:

- `resqlink_logo.json` - Main logo animation for splash screen
- `welcome_shield.json` - Welcome/onboarding animation
- `tracking_location.json` - GPS tracking animation
- `ai_chat.json` - AI assistant chat animation
- `disaster_alert.json` - Disaster alert animation

You can find free Lottie animations at:
- https://lottiefiles.com/
- https://lottie.host/

## Icons

Place the following icon files in `assets/icons/`:

- `google.png` - Google sign-in icon (32x32)
- `facebook.png` - Facebook sign-in icon (32x32)

## Images

Place the following image files in `assets/images/`:

- `map_preview.png` - Map preview for onboarding (placeholder)
- `live_map.png` - Live map placeholder for SOS screen

## Fonts

Place the following font files in `assets/fonts/`:

- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-SemiBold.ttf`
- `Poppins-Bold.ttf`
- `Inter-Regular.ttf`
- `Inter-Medium.ttf`
- `Inter-SemiBold.ttf`
- `Inter-Bold.ttf`

Download fonts from:
- https://fonts.google.com/specimen/Poppins
- https://fonts.google.com/specimen/Inter

## App Icons

For production, you'll need to generate app icons for:
- Android (various sizes for different densities)
- iOS (various sizes for different devices)

Use tools like:
- https://appicon.co/
- https://icon.kitchen/

## Placeholder Assets

The app currently uses placeholder colors and icons. For production:
1. Replace placeholder colors with actual brand colors
2. Add custom Lottie animations
3. Add actual map integration with Google Maps API key
4. Add actual Agora App ID for video calls
5. Add Firebase configuration with real project credentials

## Firebase Configuration

Update the following files with your Firebase project credentials:

1. `lib/core/constants/firebase_options.dart` - Flutter Firebase config
2. `web-admin/src/firebaseConfig.js` - React Firebase config
3. `firebase.json` - Firebase project configuration

## API Keys Required

- Google Maps API Key (for GPS tracking)
- Agora App ID (for video calls)
- Twilio API Key (for SMS - optional, can use Firebase)
- OpenAI API Key (for AI assistant - optional)

## Getting Started with Assets

1. Download Lottie animations from LottieFiles
2. Download fonts from Google Fonts
3. Generate app icons using appicon.co
4. Add Google Maps API key to your Firebase project
5. Update Firebase configuration files with your project credentials
