# ATAMI

**Sleep peacefully. Arrive confidently.**

---

## Overview

ATAMI is a Flutter-based destination alarm application that helps commuters wake up before reaching their destination by monitoring their journey in real time. Whether you're on a bus, train, or cab — ATAMI tracks your location in the background and alerts you when you're approaching your stop.

Built by **CosT**.

---

## Features

- 🔔 **Destination Alarm** — Get alerted before you arrive at your stop
- 🔐 **Google Sign-In** — Seamless one-tap authentication
- 📱 **Phone Authentication** — OTP-based login via Firebase
- 🗺️ **Google Maps** — Real-time map with route visualization
- 🔍 **Google Places Search** — Search and select any destination
- 📍 **Route Monitoring** — Continuous background location tracking
- 📏 **Wake Radius** — Configurable alert distance (500m / 1km / 2km)
- 💾 **Saved Trips** — Save, duplicate, reverse, and manage trips
- 🔁 **Recurring Trips** — Schedule daily commute alarms
- 📡 **Foreground Location Tracking** — Reliable tracking even when the screen is off
- 🔔 **Local Notifications** — Wake alerts with vibration and sound
- 🔋 **Estimated Battery Usage** — Track how much battery ATAMI consumes
- 📦 **Offline Storage** — All data stored locally using Isar database

---

## Screenshots

| Splash | Login | Dashboard | Set Trip |
|--------|-------|-----------|----------|
| ![Splash](screenshots/splash.png) | ![Login](screenshots/login.png) | ![Dashboard](screenshots/dashboard.png) | ![Set Trip](screenshots/set_trip.png) |

| Active Trip | Saved Trips | Profile |
|-------------|-------------|---------|
| ![Active Trip](screenshots/active_trip.png) | ![Saved Trips](screenshots/saved_trips.png) | ![Profile](screenshots/profile.png) |

> 📸 Screenshots will be added as the UI stabilizes.

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter |
| Language | Dart |
| State Management | Riverpod |
| Authentication | Firebase Authentication |
| Maps | Google Maps SDK |
| Places | Google Places API |
| Database | Isar (local, offline-first) |
| Design System | Material 3 |
| Notifications | Flutter Local Notifications |
| Background Services | Flutter Foreground Task |

---

## Project Structure

```
lib/
├── core/
│   ├── models/          # Isar data models (Trip, UserProfile)
│   ├── router/          # GoRouter configuration and transitions
│   ├── services/        # Location, tracking, notifications, Places API
│   ├── state/           # Riverpod providers and DatabaseService
│   └── theme/           # AtamiTheme, colors, map styles
├── features/
│   ├── auth/            # Login screen (Google + Phone)
│   ├── dashboard/       # Bottom navigation controller
│   ├── home/            # Map view with active trips
│   ├── map_picker/      # Trip Wizard and Places Search
│   ├── activity/        # Saved Trips list and management
│   ├── profile/         # Profile, Settings, Privacy
│   └── splash/          # Splash screen and session routing
└── main.dart            # App entry point

android/                 # Android platform configuration
ios/                     # iOS platform configuration
assets/                  # App icons and static assets
```

**Architecture:** ATAMI follows a feature-first architecture with Riverpod for reactive state management. Isar serves as the single source of truth for all local data. Firebase handles authentication only — no cloud database dependency.

---

## Getting Started

### Prerequisites

- Flutter SDK (3.44+)
- Android SDK (API 36)
- A Firebase project with Authentication enabled
- A Google Maps API key with Maps SDK and Places API enabled

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/yatharthkoshti/ATAMI.git
cd ATAMI

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase
# Place your google-services.json in android/app/
# Place your GoogleService-Info.plist in ios/Runner/

# 4. Add your Google Maps API key
# Android: android/app/src/main/AndroidManifest.xml
# iOS: ios/Runner/AppDelegate.swift

# 5. Run the app
flutter run
```

### Environment Variables

| Variable | Purpose |
|----------|---------|
| `ANDROID_HOME` | Path to Android SDK |
| `GRADLE_USER_HOME` | Path to Gradle cache |
| `PUB_CACHE` | Path to Dart pub cache |

---

## Roadmap

- [ ] 🤖 AI commute assistant — Smart suggestions based on travel patterns
- [ ] ☁️ Cloud synchronization — Backup trips across devices
- [ ] 👨‍👩‍👧 Family notifications — Alert family members on arrival
- [ ] 🍎 iOS version — Full iOS release
- [ ] 🧠 Smart destination prediction — Auto-suggest frequent destinations
- [ ] 🌙 Sleep mode integration — Deep integration with device sleep APIs
- [ ] 📊 Trip analytics — Weekly and monthly commute insights

---

## Current Status

🚧 **MVP under active development.**

Core functionality is working. The app supports Google and Phone authentication, trip creation with Google Maps, saved trip management, and background location tracking.

---

## Contributing

Contributions are welcome. To contribute:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Commit your changes (`git commit -m 'feat: add your feature'`)
4. Push to the branch (`git push origin feature/your-feature`)
5. Open a Pull Request

Please follow the existing code style and architecture patterns.

---

## License

This project is licensed under the terms of the [LICENSE](LICENSE) file included in this repository.

---

<p align="center">
  <b>ATAMI</b> — Built with precision by <b>CosT</b>
  <br>
  <i>Sleep peacefully. Arrive confidently.</i>
</p>
