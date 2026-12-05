# Layatanahi

**Layatanahi** is a full-featured e-commerce mobile application built with **Flutter** for browsing, discovering, and purchasing products from Afghan businesses and brands. The app connects to a **Laravel** backend API and provides a rich, localized shopping experience with advanced security, AI-powered search assistance, and offline-first capabilities.

![Flutter](https://img.shields.io/badge/Flutter-3.12-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.12-blue?logo=dart)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Linux%20%7C%20macOS%20%7C%20Windows-lightgrey)
![License](https://img.shields.io/badge/License-Private-red)

---

## Table of Contents

- [Features](#features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Services Layer](#services-layer)
- [Security](#security)
- [Internationalization](#internationalization)
- [UI Components](#ui-components)
- [Backend API](#backend-api)
- [Getting Started](#getting-started)
- [Development](#development)
- [Testing](#testing)
- [Dependencies](#dependencies)
- [Contributing](#contributing)

---

## Features

### Shopping & Catalog

- **Product Browsing**: Browse products organized by categories, brands, and businesses with rich detail pages including specifications, reviews, and variant attributes.
- **Discover & Search**: Full-text search with real-time suggestions across products, brands, and categories. Filter by price range, brand, category, stock availability, and sort order.
- **Shopping Cart**: Add products to cart with a floating cart button and animated "fly-to-cart" interaction. View cart summary in a bottom sheet.
- **Checkout Flow**: Review order details, select shipping options, and proceed to payment.
- **Order Tracking**: View order history with status updates and payment verification.

### AI-Powered Assistant

- **AI Chat**: Built-in AI chatbot that understands natural language queries about products, brands, categories, and store branches. Returns entity references with hydrated product cards for direct navigation.
- **Smart Suggestions**: As-you-type search suggestions powered by the backend, combining product names, brand names, and category labels.

### Security & Authentication

- **Two-Factor Authentication (2FA)**: Support for TOTP (Time-based One-Time Password) via authenticator apps and email-based OTP verification. QR code setup for easy enrollment.
- **Passkey Authentication**: Passwordless login using WebAuthn/Passkey standards. Supports credential registration, challenge-response authentication, and device management.
- **Connected Accounts**: Link and unlink third-party social accounts (Google, Facebook) for seamless authentication.
- **Session Management**: Persistent session storage with auth token and refresh token handling. Active device tracking and remote session revocation.
- **Security Settings**: In-app password change, 2FA enable/disable, recovery code management, and active device overview.

### Payments

- **HesabPay Integration**: Online payment processing via HesabPay checkout sessions with temporary payment links (30-minute validity).
- **Payment Verification**: Real-time order and invoice payment status checks with due amount calculation.

### Offline & Performance

- **SQLite Local Cache**: All catalog data (products, categories, brands, businesses) is cached locally in SQLite for instant loading and offline browsing.
- **Image Cache Service**: Permanent on-device photo caching with MD5-based filename generation, LRU eviction at 150 MB threshold, and transparent network fallback.
- **Data Synchronization**: Background sync with the backend on app startup. Local cache is loaded first for instant UI, then asynchronously refreshed.
- **Multi-User Partitioning**: Database records are partitioned by user ID and language code, supporting seamless account switching and language changes.

### User Experience

- **Dark Mode**: Full light/dark/system theme support with persistent preference storage.
- **RTL Support**: Complete Right-to-Left layout support for Arabic, Persian (Farsi), and Pashto languages.
- **Responsive Design**: Adaptive layouts for phones and tablets with responsive grid and list views.
- **Skeleton Loading**: Animated skeleton placeholders during async data loading for a polished user experience.
- **System UI Integration**: Adaptive status bar and navigation bar colors that match the current theme.

---

## Architecture

### API environments

API requests use the signed-in user's session token stored locally on the device. Builds without a signed-in user omit the `Authorization` header.

API endpoints are selected at build time with `--dart-define-from-file`:

- `config/local.json`: local LAN development (copy from `config/local.json.example`, e.g., `http://192.168.1.122`; git-ignored)
- `config/dev.json`: staging / QA testing (`https://test.layatanahi.store`)
- `config/production.json`: production (`https://layatanahi.store`)

```sh
flutter run --dart-define-from-file=config/local.json
flutter build apk --release --dart-define-from-file=config/dev.json
flutter build appbundle --release --dart-define-from-file=config/production.json
```

Keep secrets out of these files: values passed through `--dart-define` are embedded in the application and can be extracted.

The app follows a **service-oriented architecture** with clear separation of concerns:

```
lib/
├── main.dart                 # App entry point, theme config, localization
├── layouts/                  # Page-level UI screens and controllers
├── components/               # Reusable UI building blocks
├── widgets/                  # Shared widgets and animations
├── models/                   # Data models and catalog helpers
├── services/                 # Business logic and data services
└── l10n/                     # Internationalization strings
```

### Data Flow

1. **App Startup**: `main.dart` initializes `AppController` (storage) and `AppDataManager` (local cache) with a 4-second timeout safeguard.
2. **Background Sync**: `AppDataManager` asynchronously syncs with the Laravel backend without blocking the UI.
3. **Service Layer**: All business logic is encapsulated in singleton services that communicate with the backend via `ApiService`.
4. **Local Persistence & Caching**: `AppPreferencesStore` (`shared_preferences`) stores user preferences and cart state, `SecureTokenStorage` (`flutter_secure_storage`) stores Sanctum tokens, and `AppCacheStore` (`path_provider` JSON envelopes) retains catalog & user snapshots for up to 7 days offline with SWR and HTTP ETag/`304` revalidation.
5. **UI Layer**: Pages use `ListenableBuilder` with `AppController` for reactive state updates.

---

## Project Structure

### Layouts (`lib/layouts/`)

| File | Description |
|------|-------------|
| `app_controller.dart` | Global state: theme, locale, user profile, session, connected accounts |
| `app_layout.dart` | Root shell with bottom navigation |
| `home_layout.dart` | Home screen with products, categories, businesses, and brands tabs |
| `discover_layout.dart` | Search and filter-driven product discovery |
| `product_detail_page.dart` | Product details with live stock, reviews, and attributes |
| `checkout_page.dart` | Order review and payment flow |
| `security_settings_page.dart` | Password, 2FA, and active device management |
| `two_factor_challenge_dialog.dart` | TOTP and email OTP verification UI |
| `ai_layout.dart` | AI chatbot interface with markdown rendering |
| `message_layout.dart` | Messaging with business branches |
| `my_orders_page.dart` | Order history and status tracking |
| `my_payments_page.dart` | Payment history and verification |
| `settings_layout.dart` | App settings, language, theme, and security |
| `profile_layout.dart` | User profile view and edit |
| `auth_dialog.dart` | Authentication dialog |
| `splash_screen.dart` | Splash screen with fallback timer |
| `notification_layout.dart` | Notification center |
| `language_page.dart` | Language selection |
| `brand_products_page.dart` | Products filtered by brand |
| `category_products_page.dart` | Products filtered by category |
| `business_detail_page.dart` | Business profile and branches |
| `business_branch_page.dart` | Branch-specific details |
| `shipment_info_page.dart` | Shipping information |
| `variant_details_page.dart` | Product variant specifications |

### Components (`lib/components/`)

Reusable UI building blocks: `BrandCard`, `BusinessCard`, `CategoryCard`, `ProductDetailsSheet`, `ProductImageThumbnail`, `VariantSearchCard`, `AppAvatar`, `AppCard`, `AppChatInput`, `AppDialogs`, `AppMenuTile`, `AppOverlayBrowser`, `AppPageHeader`, `AppResponsive`, `AppSegmentedTabs`, `FloatingCartButton`, `SectionHeader`, and more.

### Widgets (`lib/widgets/`)

Shared widgets: `ProductCard` (with `stockId`, `encodedStockId`, `availableQuantity`), `SkeletonLoading`, `LayatanahiLogo`, `BrandLogos`, `CartBottomSheet`, `FlyToCartAnimation`, `AppToast`, `AppBottomNavBar`, `AppSegmentedTabs`, `AppMenuTile`.

---

## Services Layer

The services layer (`lib/services/`) provides all business logic and data access:

| Service | Description |
|---------|-------------|
| **ApiService** | HTTP client for Laravel backend. Handles GET/POST/PUT/DELETE with auth token injection, platform-aware base URL resolution (localhost for web/desktop, `10.0.2.2` for Android emulator), and custom URL overrides. |
| **AppCacheStore & AppPreferencesStore** | Versioned JSON offline cache (7-day retention, locale/user partitioning, ETag/`304` validation) backed by `path_provider` and lightweight key-value persistence backed by `shared_preferences`. |
| **AppDataManager** | Centralized data synchronization manager. Loads from local `AppCacheStore` for instant offline UI, then revalidates stale entries via SWR with the backend. Manages products, categories, brands, businesses, banners, orders, and payments. |
| **AppImageCacheService** | On-device image caching powered by `cached_network_image` and `flutter_cache_manager` (`JsonCacheInfoRepository`) with 7-day offline retention, 150 MB disk cap, and `ImageCache` memory limits. |
| **AppDateFormatter** | Date and time formatting utilities supporting Jalali (Shamsi) and Gregorian calendars. |
| **TwoFactorService** | Complete 2FA lifecycle: status check, authenticator app setup with QR code, email OTP, confirmation, and deactivation. |
| **PasskeyService** | WebAuthn/Passkey passwordless authentication. Handles login challenges, credential registration, assertion verification, and device management. |
| **ConnectedAccountService** | Third-party social account linking (Google, Facebook) with status checks, connection, and disconnection. |
| **DiscoverSearchService** | Full-text search with pagination, real-time suggestions, and advanced filtering (brand, category, price range, stock status, sort order). |
| **PaymentService** | HesabPay payment session creation, temporary link management (30-minute validity), and order payment verification. |
| **AiChatService** | AI chatbot with entity reference resolution. Parses product, brand, category, and branch references from AI responses and hydrates them with full catalog data. |
| **DeviceInfoService** | Device information collection for passkey device naming and analytics. |
| **ExternalLauncherService** | URL launching for external links (payment URLs, support links). |
| **SystemNotificationService** | System notification management and preferences. |

---

## Security

Layatanahi implements a multi-layered security approach:

- **Two-Factor Authentication**: TOTP (RFC 6238) via authenticator apps and email-based OTP with challenge tokens.
- **Passkey Authentication**: WebAuthn-compliant passwordless login with server-side challenge generation and credential management.
- **Session Persistence**: Auth tokens and refresh tokens stored in encrypted SQLite with active device tracking.
- **Connected Account Security**: Social account linking with token-based verification and password-protected disconnection.
- **API Security**: Bearer token authentication on all customer-facing endpoints.

---

## Internationalization

The app supports three languages with full RTL layout support:

| Language | Code | Direction |
|----------|------|-----------|
| English | `en` | LTR |
| Persian (Farsi) | `fa` | RTL |
| Pashto | `ps` | RTL |

Localization is managed via `flutter_localizations` with ARB files containing 1100+ translation keys covering all UI strings, error messages, and feature descriptions. The app auto-detects system locale and supports manual language switching with persistent preference storage.

RTL detection is comprehensive, supporting language codes (`ar`, `fa`, `ps`, `ur`, `he`, etc.) and script codes (`Arab`, `Hebr`, `Syrc`, etc.).

---

## UI Components

The app uses a consistent design system with:

- **Material Design 3** theming with cyan seed color
- **Dark/Light/System** theme modes with persistent preference
- **Responsive layouts** adapting to phone and tablet screen sizes
- **Skeleton loading** animations for async data states
- **Custom navigation** with bottom nav bar and RTL slide routes
- **Toast notifications** for user feedback
- **Overlay browser** for in-app web content

---

## Backend API

The app connects to a **Laravel** backend with the following key endpoints:

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/v1/customer/products` | GET | Product catalog |
| `/api/v1/customer/categories` | GET | Category list |
| `/api/v1/customer/brands` | GET | Brand list |
| `/api/v1/customer/businesses` | GET | Business list |
| `/api/v1/customer/search` | GET | Full-text search with filters |
| `/api/v1/customer/search/suggestions` | GET | Real-time search suggestions |
| `/api/v1/customer/orders` | GET | Order history |
| `/api/v1/customer/payments/hesabpay/session` | POST | Create payment session |
| `/api/v1/customer/payments/{id}` | GET | Verify payment status |
| `/api/v1/customer/profile` | GET/PUT | User profile management |
| `/api/v1/customer/connected-accounts` | GET | Connected account status |
| `/api/v1/customer/connected-accounts/{provider}` | POST/DELETE | Link/unlink social accounts |
| `/api/v1/auth/two-factor/*` | Various | 2FA management |
| `/api/v1/auth/passkeys/*` | Various | Passkey authentication |
| `/api/v1/customer/ai/chat` | POST | AI chatbot queries |

### API Configuration

The API base URL is selected at build time via `config/*.json` (`API_BASE_URL` and `APP_ENV`), defaulting to `https://layatanahi.store/api` when no define file is provided:

- **Local (`master` / `feature/*`)**: `--dart-define-from-file=config/local.json` (copy `config/local.json.example` and set your LAN IP, e.g., `http://192.168.1.122`)
- **Dev / Staging (`dev` branch)**: `--dart-define-from-file=config/dev.json` (`https://test.layatanahi.store`)
- **Production (`production` branch)**: `--dart-define-from-file=config/production.json` (`https://layatanahi.store`)

### Branch Promotion Workflow

1. `feature/*` → test locally against `config/local.json` (`192.168.1.122`) → merge into `master`.
2. PR `master` → `dev` → build and verify against `https://test.layatanahi.store`.
3. PR `dev` → `production` → build Play Store `.aab` with `config/production.json` (`https://layatanahi.store`).

---

## Getting Started

### Prerequisites

- **Flutter SDK** >= 3.12.1
- **Dart SDK** >= 3.12.1
- **Android SDK** for Android builds
- **Laravel backend** running locally (for local API development)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd layatanahi_mobile

# Install dependencies
flutter pub get

# Set up local config (git-ignored) and run against your local server
cp config/local.json.example config/local.json
flutter run --dart-define-from-file=config/local.json
```

### Running on Android Emulator or USB Device

For local API connectivity with `127.0.0.1:8000`, set up port forwarding and point `config/local.json` to `http://127.0.0.1:8000`:

```bash
adb reverse tcp:8000 tcp:8000
flutter run --dart-define-from-file=config/local.json

flutter build web --release --dart-define-from-file=config/production.json
```

---

## Development

### Code Style

The project follows the Flutter recommended lints via `flutter_lints: ^6.0.0`. Run analysis with:

```bash
flutter analyze
```

### Local Storage & Caching

Catalog, order, payment, notification, and address caches are stored as versioned JSON envelopes under `<appSupportDir>/app_cache/` (7-day offline retention with stale-while-revalidate refresh and Settings "Clear Cache"), while lightweight preferences use `shared_preferences`, tokens use `flutter_secure_storage`, and images use `cached_network_image` + `flutter_cache_manager` (`JsonCacheInfoRepository`).

---

## Testing

The project includes **17 test files** covering services, layouts, and integration scenarios:

| Test File | Coverage |
|-----------|----------|
| `widget_test.dart` | Basic widget testing |
| `api_service_test.dart` | HTTP client and response parsing |
| `ai_chat_test.dart` | AI chatbot entity resolution |
| `two_factor_auth_test.dart` | 2FA enrollment and verification |
| `passkey_test.dart` | Passkey credential management |
| `connected_accounts_test.dart` | Social account linking |
| `database_and_cache_test.dart` | SQLite operations and caching |
| `discover_search_test.dart` | Search and filtering |
| `checkout_and_attributes_test.dart` | Checkout flow and product attributes |
| `calendar_and_date_formatter_test.dart` | Date formatting utilities |
| `splash_and_connection_banner_test.dart` | Splash screen behavior |
| `layout_responsiveness_test.dart` | Responsive layout verification |
| `localization_test.dart` | Multi-language string resolution |
| `main_layout_navigation_test.dart` | Bottom navigation flow |
| `notification_settings_test.dart` | Notification preferences |
| `businesses_and_brands_test.dart` | Business and brand catalog |
| `category_and_product_detail_test.dart` | Category and product detail pages |

Run tests with:

```bash
flutter test
```

---

## Dependencies

### Production Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_localizations` | SDK | Internationalization framework |
| `intl` | ^0.20.2 | Date/time formatting and localization |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |
| `url_launcher` | ^6.3.3 | External URL launching |
| `shared_preferences` | ^2.5.6 | Lightweight preferences & cart persistence |
| `flutter_secure_storage` | ^11.2.0 | Encrypted token & account storage |
| `cached_network_image` | ^4.0.3 | Cached network image widget |
| `flutter_cache_manager` | ^3.5.0 | Disk image cache manager (JSON index) |
| `path_provider` | ^2.1.5 | File system directory access |
| `path` | ^1.9.1 | Path manipulation |
| `crypto` | ^3.0.6 | Cache key hashing |
| `http` | ^1.6.0 | HTTP client for API calls |
| `qr_flutter` | ^4.1.0 | QR code generation for 2FA |
| `device_info_plus` | ^13.3.0 | Device information |
| `flutter_markdown_plus` | ^1.0.3 | Markdown rendering in AI chat |

### Development Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_test` | SDK | Testing framework |
| `flutter_lints` | ^6.0.0 | Code style linting |

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Commit Convention

This project follows [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` New features
- `fix:` Bug fixes
- `refactor:` Code refactoring
- `test:` Test additions or updates
- `chore:` Maintenance tasks
- `docs:` Documentation changes

---

## License

This project is private and proprietary. All rights reserved.

---

## Support

Need help with Layatanahi? Reach out to our support team:

- **Email**: support@layatanahi.com
- **In-App**: Navigate to Settings → Support & Help
