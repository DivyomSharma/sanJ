# sanJ — Netflix-Style OTT Flutter Application

A production-ready, multi-platform OTT streaming app built with Flutter, powered by TMDB.

## Platforms
- Android TV (D-pad navigation, leanback UX)
- Amazon Fire TV / Firestick
- Android Mobile (touch + responsive)
- Flutter Web

## Tech Stack
| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x |
| State | Riverpod 2.x |
| Navigation | GoRouter 13.x |
| Networking | Dio 5.x |
| Player | webview_flutter 4.x |
| Data Source | TMDB API v3 |

## Setup

### 1. Clone & Install
```bash
cd sanJ
flutter pub get
```

### 2. Configure TMDB Token
Copy `.env.example` to `.env` and add your TMDB v4 Read Access Token:
```
TMDB_READ_ACCESS_TOKEN=eyJhbGciOi...your_token
```
Get one at: https://www.themoviedb.org/settings/api

### 3. Run

**Android Mobile:**
```bash
flutter run
```

**Android TV / Fire TV:**
```bash
flutter run -d <tv_device_id>
```

**Web:**
```bash
flutter run -d chrome
```

## Architecture
```
lib/
├── main.dart
├── core/           → Constants, Theme, Router
├── features/
│   ├── home/       → Data, Models, Providers, UI
│   ├── detail/     → Movie detail screen
│   ├── player/     → WebView player
│   └── search/     → Search providers + UI
└── shared/         → Reusable widgets (FocusableWrapper)
```

## TV Navigation
- All interactive elements use `FocusableWrapper` for D-pad support
- Focus scale: 1.08x with red (#E50914) border
- Horizontal rows auto-scroll to keep focused card visible
- Keys: Arrow keys, Enter, Select, GameButtonA

## License
Private — All rights reserved.
