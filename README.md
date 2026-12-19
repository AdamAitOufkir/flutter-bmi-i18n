# Flutter BMI Calculator - Internationalization (i18n)

This project is a **BMI Calculator built with Flutter**, supporting three languages:

- 🇺🇸 English (LTR layout)
- 🇫🇷 French (LTR layout)
- 🇸🇦 Arabic (RTL layout)

It uses **Flutter's localization system**, **ARB translation files**, and a custom **language provider** to support multi-language switching with layout adaptation.

---

## Folder Structure (i18n Focus)

```
/lib
├── l10n/
│   ├── app_en.arb
│   ├── app_fr.arb
│   └── app_ar.arb
├── language_provider.dart
├── main.dart
├── auth.dart
├── history_screen.dart
```

## Component Diagram

This diagram shows the main components involved in the internationalization implementation:

![Component Diagram](./diagrams/component.png)

> **Key Areas:**
>
> - **Localization folder:** ARB translation files and config (`l10n.yaml`)
> - **Generated files:** `AppLocalizations` class (code generation)
> - **Provider:** Manages current language and updates
> - **UI Screens:** Consume translations and support RTL

---

## Internationalization: How It Works

This section explains the complete internationalization process in the app, from translation resources to runtime usage, with a process diagram for clarity.

1. **Created `l10n.yaml` to configure Flutter's localization system.**
   This file tells Flutter where to find your ARB translation files, which file is the template, and what to name the generated Dart localization class. Example:

   ```yaml
   arb-dir: lib/l10n
   template-arb-file: app_en.arb
   output-localization-file: app_localizations.dart
   output-class: AppLocalizations
   ```

2. **Created ARB files:**

   - `app_en.arb` (English), `app_fr.arb` (French), `app_ar.arb` (Arabic) in `lib/l10n/`.
   - Each ARB file is a JSON-like file mapping string keys to their translations. Example:

   ```json
   {
     "appTitle": "BMI Calculator",
     "calculate": "CALCULATE",
     ...
   }
   ```

   - All user-facing text in the app is referenced by these keys, ensuring consistency and easy updates.

3. **Ran Flutter code generation to auto-generate the `AppLocalizations` class.**
   This step creates a Dart class that provides access to all your translations in a type-safe way. Run:

   ```sh
   flutter pub get
   flutter gen-l10n
   ```

4. **Implemented a `LanguageProvider` to handle locale switching and save the user's language using `SharedPreferences`.**

   - The provider manages the current app locale, persists the user's language choice, and provides a `toggleLanguage()` method to cycle between English, French, and Arabic.
   - When the language changes, the app is notified and rebuilt with the new locale.

5. **Set up localization delegates and `supportedLocales` in `main.dart`.**
   - The app is wrapped in a `ChangeNotifierProvider` for `LanguageProvider`.
   - `MaterialApp` is configured with:
     - `locale`: The current locale from `LanguageProvider`
     - `localizationsDelegates`: Includes `AppLocalizations.delegate` and Flutter's built-in delegates
     - `supportedLocales`: English, French, Arabic
   - All screens access translations using `AppLocalizations.of(context)`.
   - The language toggle button in the UI calls `languageProvider.toggleLanguage()`.
   - RTL layout is automatically handled for Arabic.

---

### How the app remembers your language

![Flowchart showing locale loading, language switching and persistence](diagrams/process.png)

## Sequence Diagram

This sequence diagram outlines the exact implementation steps taken by the developer:

![Sequence Diagram](./diagrams/sequence.png)

---

## Setup and Running the Project

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with a Dart SDK compatible with `^3.7.2`
- [Git](https://git-scm.com/downloads)
- [Firebase account](https://firebase.google.com/)
- A code editor (VS Code, Android Studio, etc.)

### Clone and install

```bash
git clone https://github.com/AdamAitOufkir/flutter-bmi-i18n.git
cd flutter-bmi-i18n
flutter pub get
```

### Firebase setup

Create a Firebase project for local testing. Enable email and password sign-in, create a Cloud Firestore database, and run `flutterfire configure` for the platforms you want to test. The app imports the generated `lib/firebase_options.dart`. The [example configuration](lib/firebase_options_example.dart) shows the expected structure.

Use a test account and sample measurements. Set Firestore rules so users can access only their own history. Keep any local service account credentials and platform configuration out of commits.

Run `flutter gen-l10n` after editing the translation files.

### Running the App

```bash
# Run on available devices
flutter run

# Run on specific platform
flutter run -d android
flutter run -d ios
flutter run -d windows
flutter run -d macos
flutter run -d web
```

### Building for Production

```bash
# Android APK
flutter build apk

# Android App Bundle
flutter build appbundle

# iOS
flutter build ios

# Web
flutter build web

# Windows
flutter build windows

# macOS
flutter build macos
```

---
