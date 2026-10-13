# FlyToAll Mobile — System Architecture & Design Specification

This document provides a comprehensive technical overview of the **FlyToAll Mobile** Flutter application. It details the Clean Architecture design, component responsibilities, state management patterns, and interactive workflow diagrams.

---

## 1. High-Level System Architecture

FlyToAll Mobile is built following **Clean Architecture principles**, enforcing strict separation of concerns into three primary layers: **Presentation**, **Domain**, and **Data**.

```mermaid
graph TD
    subgraph Presentation Layer ["Presentation Layer (UI & State)"]
        UI["Flutter Widgets / Screens<br/>(HomeScreen, FlightResultsScreen, FlightCheckoutScreen)"]
        State["State Services / Providers<br/>(AuthStateService, FlightResultStateService, FlightCheckoutStateService)"]
    end

    subgraph Domain Layer ["Domain Layer (Business Logic & Contracts)"]
        UseCases["Use Cases<br/>(LoginUseCase, RegisterUseCase, GetUserProfileUseCase)"]
        Entities["Domain Entities<br/>(UserEntity, FlightSearchResult, MergedGate)"]
        RepoContracts["Abstract Repository Contracts<br/>(AuthRepository, FlightRepository)"]
    end

    subgraph Data Layer ["Data Layer (Data Sources & Network)"]
        RepoImpl["Repository Implementations<br/>(AuthRepositoryImpl, FlightRepositoryImpl)"]
        DataSources["Remote Data Sources<br/>(AuthRemoteDataSourceImpl, ApiClient)"]
        Models["Data Models / DTOs<br/>(LoginRequest, FlightSearchResult.fromJson)"]
    end

    subgraph External ["External Infrastructure"]
        REST["Backend REST APIs<br/>(Flight Search, Booking, Fare Rules, PrePay, Users)"]
        Storage["Device Storage<br/>(SharedPreferences)"]
    end

    UI --> State
    State --> UseCases
    State --> RepoContracts
    UseCases --> RepoContracts
    RepoContracts --> Entities
    RepoImpl ..|> RepoContracts
    RepoImpl --> DataSources
    RepoImpl --> Models
    DataSources --> REST
    State --> Storage
```

---

## 2. Layer Responsibilities & Component Details

### A. Presentation Layer (`lib/features/.../presentation` & `lib/core/services`)
* **UI Widgets:** Material 3 responsive screens and modular components (`HomeScreen`, `FlightResultsScreen`, `FlightCheckoutScreen`).
* **State Management:** Provider pattern using `ChangeNotifier` and `ProxyProvider` to manage application state reactively.
* **Localization & Routing:** Internationalization via `easy_localization` (English/Arabic RTL support) and declarative routing via `go_router`.

### B. Domain Layer (`lib/features/.../domain`)
* **Entities:** Pure Business Objects (`UserEntity`) independent of database or network schemas.
* **Repository Contracts:** Abstract interfaces (`AuthRepository`, `FlightRepository`) establishing the data access contract.
* **Use Cases:** Standalone classes encapsulating business actions (`LoginUseCase`, `RegisterUseCase`).

### C. Data Layer (`lib/features/.../data` & `lib/core/api`)
* **Repository Implementations:** Concrete implementations (`AuthRepositoryImpl`, `FlightRepositoryImpl`) translating network exceptions into type-safe `Result<S, F>` objects.
* **Data Sources:** Network interfaces (`AuthRemoteDataSource`) interacting directly with the HTTP client.
* **HTTP Client:** `ApiClient` powered by Dio, configured with dynamic authorization header injection and debug-only logging interceptors.

---

## 3. Flight Search & Checkout Data Flow

The sequence diagram below illustrates the exact request-response workflow from user input to booking finalization:

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant SearchUI as FlightSearchForm
    participant ResultState as FlightResultStateService
    participant FlightRepo as FlightRepositoryImpl
    participant API as ApiClient (Dio)
    participant Backend as REST Microservices

    User->>SearchUI: Select Route, Dates & Passengers
    SearchUI->>ResultState: loadFlights()
    ResultState->>FlightRepo: searchFlights(query)
    FlightRepo->>API: GET /flights/flightsSearch/...
    API->>Backend: Search Flights Endpoint
    Backend-->>API: FlightSearchResult (JSON)
    API-->>FlightRepo: FlightSearchResult DTO
    FlightRepo-->>ResultState: Success(FlightSearchResult)

    alt Initial Response Contains Flights
        ResultState->>ResultState: Bind _allItineraries Immediately
        ResultState->>ResultState: Apply Filters & Sorting
        ResultState-->>SearchUI: Notify Listeners (Render Results)
    else Initial Response Empty (Polling Needed)
        loop Max 30 Retries (1s Interval)
            ResultState->>API: GET /Flights/FlightsResults?searchId=...
            Backend-->>API: Polling Response
            alt Polling Success & Itineraries Found
                ResultState->>ResultState: Bind Data & Stop Polling
            end
        end
    end

    User->>SearchUI: Select Flight Itinerary
    SearchUI->>ResultState: Navigate to /flight-checkout
```

---

## 4. Dependency Injection Tree (Provider Hierarchy)

The application dependency graph is instantiated in `lib/main.dart`:

```mermaid
graph TD
    Root["EasyLocalization"] --> MultiProvider["MultiProvider"]
    
    MultiProvider --> SP["Provider<SharedPreferences>"]
    MultiProvider --> AC["Provider<ApiClient>"]
    
    AC --> AuthDS["ProxyProvider -> AuthRemoteDataSourceImpl"]
    AuthDS --> AuthRepo["ProxyProvider -> AuthRepositoryImpl"]
    AuthRepo --> AuthState["ChangeNotifierProxyProvider -> AuthStateService"]
    
    AC --> FSAPI["ProxyProvider -> FlightSearchApiService"]
    AC --> FRAPI["ProxyProvider -> FlightResultApiService"]
    AC --> FCAPI["ProxyProvider -> FlightCheckoutApiService"]
    
    FRAPI & FCAPI --> FlightRepo["ProxyProvider2 -> FlightRepositoryImpl"]
    
    FSAPI & SP --> GlobalState["ChangeNotifierProxyProvider2 -> GlobalStateService"]
    FSAPI & GlobalState --> SearchState["ChangeNotifierProxyProvider2 -> FlightSearchStateService"]
    FRAPI & SearchState & GlobalState --> ResultState["ChangeNotifierProxyProvider3 -> FlightResultStateService"]
    FCAPI --> CheckoutState["ChangeNotifierProxyProvider -> FlightCheckoutStateService"]
    
    MultiProvider --> Router["MaterialApp.router (AppRouter)"]
```
