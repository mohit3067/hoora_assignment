# Favorite Services App

A modern Flutter application demonstrating Clean Architecture, BLoC pattern, and Hive for feature implementation.

## 📱 Features
- **Fetch Services**: Displays a list of services from a remote API.
- **Favorites**: Toggle favorites and view them in a dedicated tab.
- **Local Persistence**: Favorites are saved locally using Hive.
- **Themes**: Supports Light (Mustard/Gold) and Dark themes.
- **Animations**: Smooth transitions and micro-interactions.

## 🛠 Tech Stack
- **Flutter**: UI Framework (Material 3)
- **BLoC**: State Management
- **Hive**: Local Database (Key-Value Helper)
- **HTTP**: Networking
- **GetIt / DI**: (Implied/Simple DI used in Main)
- **Shimmer**: Loading Effects

## 🚀 Setup & Run

1.  **Clone the repository**
2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```
3.  **Run the App**
    ```bash
    flutter run
    ```

## 🧪 Testing

### Run Unit/Widget Tests
```bash
flutter test
```

### Run Integration Tests
```bash
flutter test integration_test/app_test.dart
```

## 📂 Folder Structure
```
lib/
├── core/           # Constants, API Client, Shared Widgets
├── features/       # Feature-based modules (Services)
│   ├── data/       # Models, Repositories, Data Sources
│   ├── logic/      # BLoC (Events, States)
│   └── presentation/ # UI (Screens, Widgets)
└── main.dart       # Entry point & Injection
```
