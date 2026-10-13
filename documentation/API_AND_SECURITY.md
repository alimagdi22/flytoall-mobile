# FlyToAll Mobile — API & Security Architecture Specification

This document details the environment configuration, network layer architecture, HTTP interceptors, authorization mechanisms, and microservices integration patterns in **FlyToAll Mobile**.

---

## 1. Environment Management (`EnvConfig`)

Application endpoints are managed dynamically through compile-time environment flags defined in `lib/core/config/env_config.dart`. This eliminates hardcoded IP addresses or domain names and allows effortless switching between Staging, QA, and Production backends.

```mermaid
graph LR
    subgraph CompileTime ["Compile-Time Configuration"]
        Flags["--dart-define Flags"] --> EnvConfig["EnvConfig"]
        EnvConfig --> Environment["Environment Facade"]
    end

    subgraph Endpoints ["Microservice Endpoints"]
        Environment --> SearchFlow["Search Flow API"]
        Environment --> BookingFlow["Booking Flow API"]
        Environment --> FareRules["Fare Rules API"]
        Environment --> PrePay["PrePay API"]
        Environment --> Users["Users API"]
        Environment --> BackOffice["Back Office API"]
    end
```

### Microservices Base URL Mappings

| Service | Environment Variable | Default Production URL |
| :--- | :--- | :--- |
| **Search Flow** | `SEARCH_FLOW_URL` | `https://flightsearch.flytoall.com` |
| **Booking Flow** | `BOOKING_FLOW_URL` | `https://flightflow.flytoall.com` |
| **Fare Rules** | `FARE_RULES_URL` | `https://flightprov.flytoall.com` |
| **PrePay API** | `PREPAY_URL` | `https://prepayapi.flytoall.com` |
| **Users API** | `USERS_URL` | `https://Usersapi.flytoall.com` |
| **Admin API** | `ADMIN_URL` | `https://adminapi.flytoall.com` |
| **Back Office** | `BACK_OFFICE_URL` | `https://backofficeapi.flytoall.com` |

---

## 2. HTTP Network Pipeline (`ApiClient`)

All network communication is handled through the central `ApiClient` in `lib/core/api/api_client.dart` backed by the `dio` package.

```mermaid
graph TD
    Request["Outgoing HTTP Request"] --> Interceptor["InterceptorsWrapper"]
    
    subgraph InterceptorChain ["Interceptors Pipeline"]
        Interceptor --> AuthHeader["Inject Authorization Header (Bearer JWT)"]
        AuthHeader --> CustomToken["Inject 'token' Header"]
    end
    
    InterceptorChain --> Network["Execute Network I/O"]
    Network --> Response["Response Handler"]
    
    subgraph Debugging ["Logging Pipeline"]
        Response --> CheckDebug{"is kDebugMode?"}
        CheckDebug -- Yes --> LogInterceptor["LogInterceptor (Full Headers & Body)"]
        CheckDebug -- No --> Silence["Silent Execution (No Leakage)"]
    end
```

### Security & Privacy Features:
1. **Dynamic JWT Injection:** On every outgoing call, if a JWT token is present in the session, `ApiClient` automatically appends `token` and `Authorization: Bearer <token>` headers.
2. **Production Privacy:** Full HTTP logging via `LogInterceptor` is restricted strictly to debug mode (`kDebugMode`), preventing user credentials or payment data from leaking into release log streams.
3. **Timeouts:** Global connection timeout is set to 45 seconds and receive timeout is set to 120 seconds for high latency search APIs.

---

## 3. Security Guidelines & Token Storage

* **Token Lifecycle:** Received JWT tokens are persisted in `SharedPreferences` (`jwt_token`) upon successful login or OTP verification.
* **Automatic Session Invalidation:** If any API request returns an HTTP 401 / Unauthorized or `Invalid Token` response message, `AuthStateService` clears stored tokens and resets the user session to `Unauthenticated`.
