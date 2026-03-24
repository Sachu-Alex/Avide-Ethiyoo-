# Avide Ethiyoo

**Smart Location Alerts & Auto Check-ins**

A Flutter app that triggers notifications and auto-sends messages when you arrive at or leave specific locations — powered by geofencing, OpenStreetMap, and local notifications.

---

## Features

- **Location Reminders** — Set geofence zones on an interactive map and get notified when you enter or exit them
- **Auto Messaging** — Automatically send pre-configured SMS/WhatsApp messages when a geofence is triggered
- **Task Management** — Attach task checklists to location reminders
- **Offline-first** — All data stored locally using Hive (no backend required)
- **No API key needed** — Uses OpenStreetMap (flutter_map) and Nominatim for geocoding

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | Flutter + Material 3 + Google Fonts |
| State Management | Riverpod |
| Navigation | go_router |
| Local Storage | Hive |
| Maps | flutter_map (OpenStreetMap) |
| Geocoding | Nominatim via HTTP |
| Location | geolocator |
| Notifications | flutter_local_notifications |
| Messaging | url_launcher (SMS / WhatsApp) |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App-wide constants
│   ├── router/          # go_router configuration
│   ├── services/        # GeofenceManager, NotificationService, MessagingService
│   ├── theme/           # Light & dark themes
│   └── utils/           # Permission utilities
├── data/
│   ├── datasources/     # Hive local data source
│   ├── models/          # Hive models (LocationReminder, Task, MessageConfig)
│   └── repositories/    # Repository implementations
├── domain/
│   ├── entities/        # Pure domain entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business logic use cases
└── presentation/
    ├── providers/        # Riverpod providers
    ├── screens/          # UI screens (home, add_location, tasks, messaging, settings)
    └── widgets/          # Reusable widgets
```

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.5.0`
- Android SDK / Xcode (for device testing)

### Setup

```bash
git clone https://github.com/Sachu-Alex/Avide-Ethiyoo-.git
cd Avide-Ethiyoo-
flutter pub get
flutter run
```

### Permissions

The app requires the following permissions at runtime:

- **Location** (always / when in use) — for geofencing
- **Notifications** — to display alerts
- **SMS** *(optional)* — for auto-messaging

---

## Screens

| Screen | Description |
|---|---|
| Splash | App launch screen |
| Onboarding | First-time permission setup |
| Home | List of all location reminders |
| Add Location | Map picker + geofence configuration |
| Tasks | Task checklist for a reminder |
| Messaging | Configure auto-send message |
| Settings | App preferences |

---

## License

This project is private and not licensed for public distribution.
