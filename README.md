<p align="center">
  <img src="assets/icon/app_icon.png" alt="ShopVibe App Icon" width="110" style="border-radius: 24px;" />
</p>

<h1 align="center">ShopVibe</h1>

<p align="center">
  A modern, production-structured <strong>Flutter E-Commerce</strong> mobile application built with Clean Architecture, <code>flutter_bloc</code> (Cubits), Material 3 Light &amp; Dark theming, and the DummyJSON REST API.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-%3E%3D3.47.0-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%3E%3D3.14.0-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/State%20Management-flutter__bloc-4F46E5" alt="flutter_bloc" />
  <img src="https://img.shields.io/badge/Material%203-Light%20%26%20Dark-F97316" alt="Material 3" />
  <img src="https://img.shields.io/badge/API-DummyJSON-16A34A" alt="DummyJSON" />
</p>

---

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Project Architecture](#project-architecture)
- [API Endpoints](#api-endpoints)
- [Demo Credentials](#demo-credentials)
- [Getting Started](#getting-started)
- [Build &amp; Release](#build--release)
- [Customizing App Identity &amp; Backend](#customizing-app-identity--backend)
- [Testing &amp; Quality](#testing--quality)

---

## Features

### App Launch &amp; Onboarding
- **Animated Splash Screen** with custom ShopVibe logo, subtle fade/scale animation, and smart routing backed by `SharedPreferences`:
  - First launch (`hasSeenOnboarding == false`) → **Onboarding**
  - Active session (`isLoggedIn == true`) → **Main Layout (Home)**
  - Otherwise → **Login**
- **3-Slide Onboarding Carousel** with smooth page indicators, **Skip**, **Next**, and **Get Started** actions (persisted so it only shows once).

### Authentication
- **Login Screen** with email/username validation, password visibility toggle, loading state, and a one-tap **Use Demo Account** button.
- **Register Screen** with Full Name, Email, Password, Confirm Password, and optional **profile photo picker** (`image_picker` — gallery or camera).
- Supports **both** locally registered accounts (`SharedPreferences`) and **DummyJSON Auth API** (`POST /auth/login`).

### Main Layout &amp; Shopping Experience
- **Material 3 Bottom Navigation Bar:** Home, Manage, Cart (with live item-count badge), and Profile.
- **Home Screen:**
  - Real-time search across products, brands, and categories.
  - Auto-sliding **Special Offers Carousel** showcasing discounted items (`discountPercentage > 10%`).
  - Horizontal **Categories** chips fetched from the API with instant filtering and a dedicated **Category Products** page.
  - Responsive **All Products Grid** with discount badges, ratings, prices, shimmer loading states, empty/error views, pull-to-refresh, and quick **Add to Cart**.
- **Product Details Screen:**
  - Multi-image gallery slider with Hero transition.
  - Brand, category, stock availability, discount pricing, rating, and description.
  - Quantity selector + **Add to Cart** bar.
  - **Customer Reviews** section rendering the DummyJSON `reviews` array (reviewer avatar, name, star rating, comment, and formatted date).

### Product Management
- Dedicated **Manage Products** tab with a Floating Action Button to add new products.
- **Add Product Form:** Title, Price, Discount (%), Category dropdown, Brand, Description, and Image URL **or** gallery photo picker. Calls `POST /products/add` and prepends the item to local state immediately (generating a unique local ID since DummyJSON always returns `195`).
- **Delete Product:** Delete action with confirmation dialog. Calls `DELETE /products/{id}` and removes the item from local state immediately.

### Shopping Cart
- Item list with thumbnail, unit/discounted price, quantity increment/decrement stepper, and item removal.
- Live **Subtotal**, **Discount Savings**, and **Total** summary.
- **Checkout** button displaying an order confirmation dialog and clearing the cart.

### Profile &amp; Settings
- Displays **Profile Photo** (tappable to update via gallery), **Full Name**, and **Email**.
- Instant **Light / Dark Mode** toggle switch persisted in `SharedPreferences`.
- Dedicated static pages: **Privacy Policy**, **About Us**, and **Contact Us** (with inquiry form validation).
- **Logout** with confirmation dialog — clears active session while preserving `hasSeenOnboarding = true`.

---

## Screenshots

| Onboarding | Login | Home (Light) | Home (Dark) |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/onboarding.png" alt="Onboarding" width="200" /> | <img src="screenshots/login.png" alt="Login" width="200" /> | <img src="screenshots/home.png" alt="Home Light Mode" width="200" /> | <img src="screenshots/home_dark.png" alt="Home Dark Mode" width="200" /> |

| Product Details | Manage Products | Cart | Profile |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/product_details.png" alt="Product Details" width="200" /> | <img src="screenshots/manage.png" alt="Manage Products" width="200" /> | <img src="screenshots/cart.png" alt="Cart" width="200" /> | <img src="screenshots/profile.png" alt="Profile" width="200" /> |

---

## Tech Stack

| Category | Packages / Tools |
| --- | --- |
| **Framework** | Flutter (`>=3.47.0`), Dart (`>=3.14.0`) |
| **UI** | `material_ui: ^1.1.0` (Material 3 Light &amp; Dark themes), `cupertino_icons: ^1.0.8` |
| **State Management** | `flutter_bloc: ^9.1.4`, `equatable: ^3.0.0` |
| **Networking** | `dio: ^5.11.1` (auth &amp; debug logging interceptors, unified error mapper) |
| **Local Storage** | `shared_preferences: ^2.5.6` |
| **Media &amp; UX** | `cached_network_image: ^4.1.2`, `image_picker: ^1.2.4`, `shimmer: ^4.0.0` |
| **Utilities** | `intl: ^0.20.3` |
| **App Icons** | `flutter_launcher_icons: ^0.14.4` |

---

## Project Architecture

Feature-first **Clean Architecture** separating `data` (models &amp; repositories) and `presentation` (Cubits, screens &amp; widgets):

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── api_constants.dart
│   │   ├── app_constants.dart
│   │   └── storage_keys.dart
│   ├── error/
│   │   ├── app_exception.dart
│   │   └── error_mapper.dart
│   ├── network/
│   │   ├── api_client.dart
│   │   └── dio_interceptors.dart
│   ├── storage/
│   │   └── local_storage_service.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_theme.dart
│   │   └── theme_cubit.dart
│   ├── utils/
│   │   ├── formatters.dart
│   │   └── validators.dart
│   └── widgets/
│       ├── app_logo.dart
│       ├── app_network_image.dart
│       ├── empty_state_widget.dart
│       ├── error_state_widget.dart
│       └── shimmer_widgets.dart
└── features/
    ├── onboarding/
    │   └── presentation/screens/          # SplashScreen, OnboardingScreen
    ├── auth/
    │   ├── data/{models,repositories}/    # UserModel, AuthRepository
    │   └── presentation/{cubit,screens}/  # AuthCubit, LoginScreen, RegisterScreen
    ├── home/
    │   ├── data/{models,repositories}/    # ProductModel, CategoryModel, ReviewModel, ProductRepository
    │   └── presentation/
    │       ├── cubit/                     # HomeCubit, ProductDetailsCubit
    │       ├── screens/                   # MainLayoutScreen, HomeScreen, CategoryProductsScreen, ProductDetailsScreen
    │       └── widgets/                   # OffersCarousel, CategoryChipsList, ProductCard, ReviewCard
    ├── product_management/
    │   └── presentation/{screens,widgets}/# ManageProductsScreen, AddProductScreen, ManageProductTile
    ├── cart/
    │   ├── data/models/                   # CartItemModel
    │   └── presentation/{cubit,screens,widgets}/ # CartCubit, CartScreen, CartItemCard, CartSummaryCard
    └── profile/
        └── presentation/screens/          # ProfileScreen, PrivacyPolicyScreen, AboutUsScreen, ContactUsScreen
```

---

## API Endpoints

Primary data source: **[DummyJSON](https://dummyjson.com)**

| Action | Method | Endpoint |
| --- | :---: | --- |
| All Products | `GET` | `/products?limit=100` |
| Categories List | `GET` | `/products/categories` |
| Products by Category | `GET` | `/products/category/{slug}` |
| Product Details (with reviews) | `GET` | `/products/{id}` |
| Add Product | `POST` | `/products/add` |
| Delete Product | `DELETE` | `/products/{id}` |
| Login | `POST` | `/auth/login` |

---

## Demo Credentials

You can register any new account directly inside the app (saved locally via `SharedPreferences`), or sign in with the DummyJSON demo account:

- **Username:** `emilys`
- **Password:** `emilyspass`

*(Tap **Use Demo Account** on the Login screen to auto-fill these credentials.)*

---

## Getting Started

### Prerequisites
- Flutter SDK `>=3.47.0`
- Dart SDK `>=3.14.0`
- Android Studio / Xcode / VS Code with a connected device or emulator

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/MohamedElHussein12/Ecommerce-shopVibe.git
cd Ecommerce-shopVibe

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

> **Windows Tip (multi-drive setups):** If your project is on a different drive than your Pub cache (e.g., `D:\` vs `C:\`), `android/gradle.properties` includes `kotlin.incremental=false` to avoid Kotlin incremental cache errors during Android builds.

---

## Build &amp; Release

```bash
# Standard universal release APK (Android)
flutter build apk --release

# Smaller per-ABI APKs (recommended for distribution)
flutter build apk --release --split-per-abi
```

Output path:
- Universal APK: `build/app/outputs/flutter-apk/app-release.apk`
- Per-ABI APKs: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`

> **Android Package ID:** `com.shopvibe.store` (configured in `android/app/build.gradle.kts`). Before publishing to Google Play, configure a release signing keystore instead of the default debug signing config.

---

## Customizing App Identity &amp; Backend

### Change App Icon
1. Replace `assets/icon/app_icon.png` (1024×1024 PNG recommended).
2. Regenerate Android &amp; iOS launcher icons:
   ```bash
   dart run flutter_launcher_icons
   ```

### Change App Name
- Constants: `lib/core/constants/app_constants.dart` (`appName`)
- Android: `android/app/src/main/AndroidManifest.xml` (`android:label`)
- iOS: `ios/Runner/Info.plist` (`CFBundleDisplayName`, `CFBundleName`)

### Swap API Backend
All product API calls go through the abstract `ProductRepository` interface (`lib/features/home/data/repositories/product_repository.dart`). To switch from DummyJSON to another backend (e.g., `https://accessories-eshop.runasp.net/scalar/`):
1. Update endpoints in `lib/core/constants/api_constants.dart`.
2. Create a new class implementing `ProductRepository`.
3. Swap `DummyJsonProductRepository(apiClient)` in `lib/main.dart`.

---

## Testing &amp; Quality

```bash
# Static analysis
flutter analyze

# Unit &amp; widget tests
flutter test
```

Included tests (`test/widget_test.dart`):
- Email &amp; price form validators
- `CartCubit` subtotal, discount, total, and clear logic
- `ShopVibeApp` splash branding and navigation to onboarding
- `OffersCarousel` narrow-viewport overflow regression test (`360px` width)
