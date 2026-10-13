# FlyToAll Mobile App

**FlyToAll Mobile** is a cross-platform mobile application built with Flutter, Provider, and Clean Architecture principles for flight search, comparison, booking, and user account management.

---

## 🏗 System Architecture & Technology Stack

* **Framework:** Flutter (Dart SDK ^3.11.5)
* **Architecture:** Clean Architecture (Presentation, Domain, Data)
* **State Management:** Provider (`MultiProvider`, `ChangeNotifierProxyProvider`)
* **Navigation & Routing:** `go_router`
* **HTTP Client:** `dio` (with dynamic auth interceptors & debug-mode logging)
* **Localization:** `easy_localization` (English & Arabic with RTL support)
* **Error Handling:** Functional `Result<S, F>` sealed type pattern

---

## 📁 Directory Structure

```text
lib/
├── core/                         # Network APIs, Environment Config, Routing, Common Utilities
│   ├── api/                      # Dio Client & Microservice API Services
│   ├── common/                   # Result<S, F> & ApiResponse Models
│   ├── config/                   # EnvConfig (--dart-define Support)
│   ├── routes/                   # AppRouter (GoRouter Setup)
│   ├── services/                 # Application State Providers
│   ├── theme/                    # Light & Dark Material App Themes
│   └── utils/                    # Responsive & Encryption Utilities
├── features/                     # Feature Modules (Clean Architecture)
│   ├── auth/                     # Auth Domain, Data, & Presentation
│   ├── flights/                  # Flight Search, Filtering, & Checkout
│   └── home/                     # Home Screen Components & Search Form
├── models/                       # Global & Shared DTO Models
└── main.dart                     # App Entry & Provider Dependency Injection
```

---

## 🚀 Getting Started

### Prerequisites
* Flutter SDK (3.22+ recommended)
* Android Studio / Xcode

### Setup & Run
1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Run local application:
   ```bash
   flutter run
   ```

3. Run with custom environment settings compile-time:
   ```bash
   flutter run --dart-define=SEARCH_FLOW_URL=https://flightsearch.flytoall.com
   ```

---

## 🧪 Testing

Run automated unit tests:
```bash
flutter test
```

Run static analysis:
```bash
flutter analyze
```
