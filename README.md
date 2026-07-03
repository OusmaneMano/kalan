# Kalan — Multilingual Tech Learning Platform 🎓🌍

> Learn to code **in your language** — French, Bambara, Wolof and more.
> Built with Flutter · Spring Boot · PostgreSQL · Deployed on Render.

---

## 🌍 About

Kalan (*"to learn"* in Bambara) is a tech learning platform for Africa and the diaspora.
It teaches Java, Flutter, SQL, Spring Boot, Git and more — in African languages.

**Target audience:** African and diaspora developers who learn better in their mother tongue.

---

## 📱 Screenshots

| Landing | Login | Home | Catalog |
|---|---|---|---|
| ![landing](screenshots/landing.png) | ![login](screenshots/login.png) | ![home](screenshots/home.png) | ![catalog](screenshots/catalog.png) |

---

## ⚙️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x |
| State management | Riverpod |
| HTTP client | Dio |
| Auth | JWT + Google Sign-In |
| Localization | Flutter ARB (12 languages planned) |
| Storage | SharedPreferences |
| Backend | Spring Boot 3 (separate repo) |
| Database | PostgreSQL on Render |

---

## 🗂️ Project Structure

```
lib/
├── core/
│   ├── providers/
│   │   ├── auth_provider.dart     # Auth state (JWT + Google)
│   │   └── locale_provider.dart   # Language switcher
│   ├── services/
│   │   └── api_service.dart       # All API calls to backend
│   ├── theme/
│   │   └── app_theme.dart
│   └── constants/
├── features/
│   └── auth/
│       └── presentation/
│           └── pages/
│               ├── landing_page.dart
│               ├── login_page.dart
│               ├── home_page.dart
│               ├── catalog_page.dart
│               ├── course_detail_page.dart
│               ├── lesson_page.dart
│               ├── my_learning_page.dart
│               └── profile_page.dart
├── shared/
│   ├── lang_meta.dart             # Supported languages metadata
│   └── models/
└── l10n/
    ├── app_fr.arb                 # French strings
    └── app_en.arb                 # English strings
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.x
- Dart 3.x
- A running instance of [kalan-backend](https://github.com/OusmaneMano/kalan-backend)

### Setup

```bash
# Clone
git clone https://github.com/OusmaneMano/kalan.git
cd kalan

# Install dependencies
flutter pub get

# Generate localizations
flutter gen-l10n

# Run on Chrome
flutter run -d chrome --web-port 7357

# Run on Android
flutter run -d android

# Build APK
flutter build apk --release
```

### Environment

The API URL is configured in `lib/core/services/api_service.dart`:

```dart
static const String baseUrl = 'https://kalan-backend.onrender.com/api/v1';
```

Change this for local development:
```dart
static const String baseUrl = 'http://localhost:8080/api/v1';
```

---

## 🌐 Features

- **12 languages** — French, Bambara, Wolof, English (more coming)
- **Google Sign-In** — Web, Android, iOS
- **JWT Auth** — Email + password
- **Geo-based pricing** — FCFA for West Africa, EUR for Europe, USD for USA
- **Offline support** — Download lessons (coming soon)
- **Course catalog** — Filter by topic, level, language
- **Lesson player** — Video, Notes, Quiz, Forum
- **Certificates** — On course completion

---

## 💳 Payment Methods

- Wave (Mali, Sénégal, Côte d'Ivoire)
- Orange Money
- MTN Money
- Stripe
- PayPal
- Visa / Mastercard

---

## 🔗 Backend

API: [kalan-backend](https://github.com/OusmaneMano/kalan-backend)
Live: `https://kalan-backend.onrender.com`

---

## 📄 License

MIT — feel free to use and adapt for African tech projects.

---

*Built with ❤️ for Africa and the diaspora.*