# 🎮 Domino Game - Flutter + Firebase

A full-featured classic Domino mobile game built with Flutter and Firebase.

## Features

### 🎯 Gameplay
- **Classic Domino rules** with a standard set of 28 tiles (0|0 to 6|6)
- **Single-player mode** with AI opponent (Easy / Medium / Hard difficulty)
- **Online multiplayer** with real-time sync via Firebase Realtime Database
- Invite friends via 6-character invite code
- Up to 4 players per game
- Automatic turn management and blocked game resolution

### 🔐 Authentication
- Email / Password registration and login
- Google Sign-In
- Password reset via email
- Secure token-based session management

### 📊 Statistics & Progress
- Total games, wins, losses, streaks
- Win rate and average score
- Global and friends-only leaderboard
- **10 Achievements / Trophies** (First Win, 10 Wins, Win Streak 5, etc.)
- ELO-based rating system

### 🌐 Localization
- **Ukrainian** 🇺🇦
- **English** 🇬🇧

### 🔔 Notifications
- Push notifications for game invitations and results (Firebase Messaging)
- Local notifications for foreground messages

### ⚙️ Technical
- Responsive layout for phones and tablets
- Light / Dark theme (system preference)
- Offline-first design with Firebase sync
- Material Design 3

---

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── config/
│   ├── app_config.dart           # Theme, constants
│   └── firebase_config.dart      # Firebase options
├── models/
│   ├── domino.dart               # DominoTile model + tile generation
│   ├── player.dart               # Player model (human & AI)
│   ├── game.dart                 # Game, GameBoard models
│   └── user.dart                 # AppUser, GameStats, Achievement
├── services/
│   ├── auth_service.dart         # Firebase Auth
│   ├── firebase_service.dart     # Firestore + Realtime DB
│   ├── game_service.dart         # Core game logic
│   ├── ai_service.dart           # AI opponent strategies
│   └── notification_service.dart # FCM + local notifications
├── providers/
│   ├── auth_provider.dart        # Auth state management
│   ├── game_provider.dart        # Active game state
│   └── user_provider.dart        # User profile & stats
├── router/
│   └── app_router.dart           # GoRouter navigation
├── screens/
│   ├── auth/                     # Login, Register, ForgotPassword
│   ├── home/                     # Home, Settings
│   ├── game/                     # Game screen
│   ├── results/                  # Results screen
│   └── profile/                  # Profile, Leaderboard
├── widgets/
│   ├── domino_tile_widget.dart   # Single tile UI
│   ├── player_hand_widget.dart   # Player's hand
│   └── game_board_widget.dart    # Game board
├── l10n/
│   ├── app_localizations.dart    # Base class
│   ├── app_localizations_uk.dart # Ukrainian strings
│   └── app_localizations_en.dart # English strings
└── utils/
    ├── constants.dart            # App-wide constants
    └── helpers.dart              # Utility functions
```

---

## Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Dart 3.0+
- Firebase project (see Firebase setup below)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/mamont6794/domino-game.git
   cd domino-game
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase** (see below)

4. **Run the app**
   ```bash
   flutter run
   ```

---

## Firebase Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project: **domino-game**
3. Enable the following services:
   - Authentication (Email/Password + Google)
   - Firestore Database
   - Realtime Database
   - Cloud Messaging
   - Analytics

### 2. Add Android App
1. Register app with package name: `com.example.domino_game`
2. Download `google-services.json`
3. Place it in `android/app/`

### 3. Add iOS App
1. Register app with bundle ID: `com.example.dominoGame`
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/`

### 4. Update Firebase Config
Edit `lib/config/firebase_config.dart` and replace placeholder values:
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_API_KEY',
  appId: 'YOUR_ACTUAL_APP_ID',
  ...
);
```

### 5. Firestore Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    match /games/{gameId} {
      allow read, write: if request.auth != null;
    }
    match /ratings/{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 6. Realtime Database Rules
```json
{
  "rules": {
    "active_games": {
      "$gameId": {
        ".read": "auth != null",
        ".write": "auth != null"
      }
    },
    "lobby": {
      ".read": "auth != null",
      ".write": "auth != null"
    }
  }
}
```

---

## Game Rules

1. Each player starts with **7 tiles**
2. The player with the **highest double** goes first
3. On each turn, a player must place a tile that matches one **open end** of the chain
4. If no valid move exists, the player **draws from the boneyard**
5. If the boneyard is empty, the player must **pass**
6. The game ends when:
   - A player **plays all their tiles** (they win)
   - **All players are blocked** (player with lowest pip count wins)
7. **Score** = sum of opponents' remaining pips

---

## AI Difficulty Levels

| Level | Strategy |
|-------|----------|
| **Easy** | Random valid move |
| **Medium** | Prefers doubles, then highest-value tiles |
| **Hard** | Strategic scoring: blocks opponents, maximizes future playability |

---

## Tech Stack

| Technology | Usage |
|------------|-------|
| Flutter 3+ | UI framework |
| Dart 3+ | Programming language |
| Firebase Auth | User authentication |
| Cloud Firestore | User profiles, game history, leaderboard |
| Firebase Realtime DB | Real-time multiplayer sync |
| Firebase Messaging | Push notifications |
| Provider | State management |
| GoRouter | Navigation |
| SharedPreferences | Local settings |
| share_plus | Share results |

---

## Contributing

Pull requests are welcome! Please open an issue first to discuss what you'd like to change.

## License

MIT License — see [LICENSE](LICENSE) for details.
