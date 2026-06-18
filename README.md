<p align="center">
  <img src="assets/images/swaad_logo.png" alt="Swaad Logo" width="120" height="120"/>
</p>

<h1 align="center">Swaad — Smart Kitchen AI</h1>

<p align="center">
  <em>A culturally-aware, AI-powered recipe & kitchen management app for Indian households</em>
  <br/><br/>
  <img src="https://img.shields.io/badge/Flutter-3.11-blue?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/license-MIT-green" alt="License"/>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web-lightgrey" alt="Platform"/>
</p>

---

## Overview

**Swaad** (Hindi: स्वाद — "Taste") bridges traditional Indian culinary heritage with modern convenience. It offers personalized meal planning, smart ingredient management, multi-lingual voice-first search, and AI-powered recipe discovery — all tailored to Indian kitchens.

### Why Swaad?

Indian cooking is incredibly diverse — 29 states, dozens of cuisines, hundreds of ingredients, and thousands of recipes passed down orally. Existing apps are built for Western kitchens. Swaad is built _for India, by India_:

- Understands regional ingredients (tamarind, curry leaves, kokum, etc.)
- Supports voice input in 7+ Indian languages
- Respects dietary preferences (no onion/no garlic, Jain, vegan, etc.)
- Works offline for core features

---

## Features

### Smart Recipe Discovery
- AI recommendations based on ingredients you already have
- Regional cuisine filters: North Indian, South Indian, East Indian, West Indian, and specialty sub-regions
- Dietary preference support: Vegetarian, Vegan, Jain (No Onion/No Garlic), Eggetarian
- Nutritional breakdown and portion scaling

### Multi-lingual Voice Search
- Speech-to-text in Hindi, Tamil, Bengali, Telugu, Marathi, Gujarati, and English
- Text-to-speech for hands-free cooking
- Context-aware language detection

### Smart Kitchen Management
- Barcode/OCR ingredient scanner for inventory tracking
- Expiry date tracking with push notifications
- Auto-generated shopping lists based on meal plans
- "What can I cook?" — instant suggestions from available ingredients

### Step-by-step Cooking Assistant
- Voice-guided cooking mode
- Timers for each step
- Ingredient substitution suggestions
- Cultural cooking tips & techniques

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter 3.x (Dart) |
| **State Management** | Riverpod |
| **Navigation** | GoRouter |
| **Local Storage** | Hive, SharedPreferences |
| **Network** | Dio, Retrofit |
| **AI/ML** | Google ML Kit, Google Generative AI (Gemini) |
| **Voice** | speech_to_text, flutter_tts |
| **Localization** | flutter_localizations + intl (7 languages) |
| **Analytics** | Firebase Analytics, Crashlytics |
| **CI/CD** | GitHub Actions |

---

## Project Structure

```
lib/
├── core/
│   ├── theme/              # Theme, colors, typography
│   ├── network/            # API client, interceptors
│   ├── storage/            # Local DB, caching
│   └── core.dart           # App models & services
├── features/
│   ├── home/               # Home screen & dashboard
│   ├── recipe_detail/      # Recipe viewer
│   ├── voice_search/       # Voice-first search
│   ├── meal_planner/       # Weekly meal planning
│   ├── smart_inventory/    # Ingredient tracking
│   ├── shopping_list/      # Shopping list generator
│   └── profile_settings/   # User preferences
├── widgets/                # Reusable components
└── main.dart              # Entry point
```

---

## Quick Start

### Prerequisites

- Flutter SDK 3.11.5+ ([install guide](https://docs.flutter.dev/get-started/install))
- Android Studio or VS Code with Flutter plugin
- A Gemini API key (optional, for AI features)

### Setup

```bash
# Clone the repo
git clone https://github.com/peter14l/swaad-smart-kitchen-ai.git
cd swaad-smart-kitchen-ai

# Install dependencies
flutter pub get

# Generate code (json_serializable, retrofit, etc.)
dart run build_runner build --delete-conflicting-outputs

# Run in debug mode
flutter run
```

### Environment Variables

Copy `.env.example` to `.env` and configure:

```env
GEMINI_API_KEY=your_gemini_api_key_here
```

### Building Release APKs

```bash
# Build debug APK
flutter build apk --debug

# Build signed release APKs (split by ABI)
flutter build apk --release --split-per-abi

# Output: build/app/outputs/flutter-apk/
#   app-arm64-v8a-release.apk   — Modern 64-bit devices
#   app-armeabi-v7a-release.apk — Older 32-bit devices
#   app-x86_64-release.apk      — Emulators
```

> **Note**: To build a signed release locally, set up `android/key.local.properties` (see [Signing](#signing)).

---

## Signing

### Local Development

Create `android/key.local.properties`:

```properties
storePassword=swaad123
keyPassword=swaad123
keyAlias=swaad
storeFile=../app/swaad-release-keystore.jks
```

A development keystore (`swaad-release-keystore.jks`) is provided in the repo for local builds. **For production, generate your own keystore and never commit it:**

```bash
keytool -genkey -v -keystore release-keystore.jks \
  -alias my-alias -keyalg RSA -keysize 2048 -validity 10000
```

### CI/CD (GitHub Actions)

The release workflow expects these [GitHub Secrets](https://docs.github.com/en/actions/security-guides/using-secrets-in-github-actions):

| Secret | Description |
|--------|------------|
| `KEYSTORE_BASE64` | Base64-encoded `.jks` keystore (`base64 -w0 release-keystore.jks`) |
| `SIGNING_STORE_PASSWORD` | Keystore password |
| `SIGNING_KEY_PASSWORD` | Key password |
| `SIGNING_KEY_ALIAS` | Key alias |

Push a version tag to trigger a signed release:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The workflow builds APKs split per ABI, uploads them as release artifacts, and creates a GitHub Release.

---

## CI/CD Pipelines

| Workflow | Trigger | Description |
|----------|---------|-------------|
| `CI Build` | Push/PR to `main` | Runs `flutter analyze` and `flutter test` |
| `Build & Release` | Tag push `v*` | Builds signed release APKs (split per ABI) and creates a GitHub Release |

---

## Localization

Swaad supports 7 Indian languages via `flutter_localizations` + `intl`:

| Language | Code |
|----------|------|
| English | `en` |
| Hindi | `hi` |
| Tamil | `ta` |
| Bengali | `bn` |
| Telugu | `te` |
| Marathi | `mr` |
| Gujarati | `gu` |

The app auto-detects the device locale. Users can also switch manually in Settings.

---

## Roadmap

### Phase 1 — Current
- Core recipe management & discovery
- Multi-lingual voice search
- Smart ingredient inventory
- Meal planning & shopping lists

### Phase 2 — Next 6 Months
- Community recipe sharing & social features
- E-commerce integration for ingredient ordering
- AR portion guide & cooking assistance
- Advanced AI recommendations (Gemini fine-tuned)

### Phase 3 — Long Term
- Personalized AI cooking assistant
- Nutritional tracking & health insights
- Meal delivery service integration
- Cultural cooking workshops & video tutorials

---

## Contributing

We welcome contributions! Please see our guidelines:

1. **Fork** the repository
2. Create a **feature branch** (`feature/amazing-feature`)
3. **Commit** your changes with clear messages
4. **Push** to your fork
5. Open a **Pull Request**

### Code Style

- Follow [Flutter style guide](https://github.com/flutter/flutter/wiki/Style-guide-for-Flutter-repo)
- Use Riverpod for state management
- Write unit & widget tests for new features
- Run `flutter analyze` before submitting

---

## License

Distributed under the MIT License. See `LICENSE` for more information.

---

## Acknowledgments

- The Flutter & Dart teams for the amazing framework
- Google ML Kit & Generative AI teams
- Our beta testers across India for invaluable feedback
- The Indian culinary community for cultural insights

---

<p align="center">
  Made with ❤️ for the Indian kitchen community
  <br/>
  <a href="https://github.com/peter14l/swaad-smart-kitchen-ai">GitHub</a>
  ·
  <a href="https://github.com/peter14l/swaad-smart-kitchen-ai/issues">Report Bug</a>
  ·
  <a href="https://github.com/peter14l/swaad-smart-kitchen-ai/issues">Request Feature</a>
</p>
