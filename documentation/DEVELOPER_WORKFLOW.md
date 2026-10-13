# FlyToAll Mobile — Developer Workflow & Sitemap Guide

This guide details the complete developer workflow, codebase sitemap, error handling patterns, state management conventions, and step-by-step testing instructions for **FlyToAll Mobile**.

---

## 1. Codebase Sitemap & Directory Structure

```text
lib/
├── core/                         # Core Shared Utilities & Services
│   ├── api/                      # Microservice API Services & HTTP Client
│   │   ├── api_client.dart       # Dio HTTP Client with Interceptors
│   │   ├── environment.dart      # Environment Endpoint Facade
│   │   ├── auth_api_service.dart # Auth Network Service
│   │   ├── flight_search_api_service.dart
│   │   ├── flight_result_api_service.dart
│   │   └── flight_checkout_api_service.dart
│   ├── common/                   # Global Common Patterns
│   │   ├── result.dart           # Functional Result<S, F> Sealed Type
│   │   └── api_response.dart     # Standard API Response Wrapper
│   ├── config/
│   │   └── env_config.dart       # Compile-Time Environment Configuration
│   ├── constants/
│   │   └── recommended_airports.dart
│   ├── extensions/
│   │   └── string_extensions.dart
│   ├── routes/
│   │   └── app_router.dart       # Declarative GoRouter Setup
│   ├── services/                 # Application State Notifiers
│   │   ├── auth_state_service.dart
│   │   ├── flight_search_state_service.dart
│   │   ├── flight_result_state_service.dart
│   │   ├── flight_checkout_state_service.dart
│   │   └── global_state_service.dart
│   ├── theme/
│   │   └── app_theme.dart        # Material Light & Dark Themes
│   └── utils/
│       ├── encryption_utils.dart
│       └── responsive_utils.dart
│
├── features/                     # Feature Modules (Clean Architecture)
│   ├── auth/                     # Authentication Feature
│   │   ├── data/                 # Data Sources & Repository Implementations
│   │   │   ├── datasources/auth_remote_data_source.dart
│   │   │   └── repositories/auth_repository_impl.dart
│   │   ├── domain/               # Business Entities, Interfaces & Use Cases
│   │   │   ├── entities/user_entity.dart
│   │   │   ├── repositories/auth_repository.dart
│   │   │   └── usecases/         # LoginUseCase, RegisterUseCase, etc.
│   │   └── presentation/         # Auth UI Screens
│   │       ├── login_screen.dart
│   │       ├── register_screen.dart
│   │       ├── otp_screen.dart
│   │       ├── forgot_password_screen.dart
│   │       └── profile_screen.dart
│   ├── flights/                  # Flight Search & Checkout Feature
│   │   ├── data/
│   │   │   └── repositories/flight_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/         # flight_search_result.dart, payment_gateway.dart
│   │   │   └── repositories/flight_repository.dart
│   │   └── presentation/         # Flight Search Results & Checkout UI
│   │       ├── flight_results_screen.dart
│   │       ├── flight_checkout_screen.dart
│   │       └── widgets/          # PassengerForm, FareBreakdown, BrandedFares, etc.
│   └── home/                     # Home Screen Module
│       ├── home_screen.dart
│       └── widgets/              # FlightSearchForm, PopularDestinations, WhyUs, etc.
│
├── models/                       # Legacy Data Transfer Models (DTOs)
│   ├── auth_models.dart
│   ├── flight_result_models.dart
│   └── global_models.dart
│
├── shared/                       # Shared Across Features
│   └── widgets/                  # MainLayout, AppSideNav, GlobalHeaderActions
└── main.dart                     # App Entry Point & Provider Assembly
```

---

## 2. Core Developer Workflows & Patterns

### A. Functional Error Handling (`Result<S, F>`)
All repository calls return a `Result<S, F>` object. Use `.fold()` to handle Success and Failure cases safely:

```dart
final result = await _authRepository.login(email, password);

result.fold(
  onSuccess: (token) {
    // Handle successful authentication
  },
  onFailure: (errorMessage) {
    // Handle error message gracefully in UI
  },
);
```

### B. Environment Configuration (`--dart-define`)
Run or build the app with custom backend environment endpoints using compile-time flags:

```bash
# Run with custom Search Flow API
flutter run --dart-define=SEARCH_FLOW_URL=https://custom-search.flytoall.com

# Build release APK with custom Users API
flutter build apk --release --dart-define=USERS_URL=https://custom-users.flytoall.com
```

### C. State Notification & Provider Access
Access state services using `context.read<T>()` for actions or `context.watch<T>()` / `Consumer<T>` for UI rebuilds:

```dart
// Execute action without rebuilding widget
context.read<AuthStateService>().login(email, password);

// Consume state reactively
Consumer<AuthStateService>(
  builder: (context, authState, child) {
    if (authState.isLoading) return const CircularProgressIndicator();
    return Text(authState.user?.fullName ?? '');
  },
);
```

---

## 3. Step-by-Step Development & Testing Workflow

```mermaid
graph TD
    A["1. Create / Modify Feature Code"] --> B["2. Implement Domain Interfaces & Data Impl"]
    B --> C["3. Add Unit Tests in test/ Directory"]
    C --> D["4. Run Automated Test Suite (flutter test)"]
    D --> E["5. Verify Static Analysis (flutter analyze)"]
    E --> F["6. Run Application (flutter run)"]
```

### Automated Testing Commands
Run the automated unit test suite from the root directory:

```bash
# Run all unit tests
flutter test

# Run specific test file
flutter test test/features/auth/domain/login_usecase_test.dart

# Run static analysis
flutter analyze
```

---

## 4. Key Feature Execution Diagrams

### User Authentication Flow

```mermaid
stateDiagram-v2
    [*] --> Unauthenticated
    Unauthenticated --> LoggingIn: Submit Login Form
    LoggingIn --> Authenticated: Success (JWT Stored)
    LoggingIn --> Unauthenticated: Failure (Show Error)
    Unauthenticated --> Registering: Click Register
    Registering --> OTPVerification: Success
    OTPVerification --> Authenticated: OTP Validated
    Authenticated --> Unauthenticated: Logout / Token Expired
```

### Checkout & Payment Processing Flow

```mermaid
stateDiagram-v2
    [*] --> SelectItinerary
    SelectItinerary --> PassengerDetails: Step 1 (Passenger Info)
    PassengerDetails --> SelectPaymentGateway: Step 2 (Select Gateway)
    SelectPaymentGateway --> PaymentWebview: Credit Card / KNET / Mada Selected
    PaymentWebview --> BookingConfirmed: Payment Callback Success
    PaymentWebview --> SelectPaymentGateway: Payment Callback Cancelled/Failed
    SelectPaymentGateway --> BookingConfirmed: Pay Later Selected
```
