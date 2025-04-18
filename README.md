# 📱 Flutter BMI Calculator – Internationalization (i18n)

This project is a **BMI Calculator built with Flutter**, supporting three languages:

- 🇺🇸 English (LTR layout)
- 🇫🇷 French (LTR layout)
- 🇸🇦 Arabic (RTL layout)

It uses **Flutter's localization system**, **ARB translation files**, and a custom **language provider** to support multi-language switching with layout adaptation.

---

## 📁 Folder Structure (i18n Focus)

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

## 🧩 Component Diagram

This diagram shows the main components involved in the internationalization implementation:

![Component Diagram](./diagrams/component.png)

> **Key Areas:**
>
> - **Localization folder:** ARB translation files and config (`l10n.yaml`)
> - **Generated files:** `AppLocalizations` class (code generation)
> - **Provider:** Manages current language and updates
> - **UI Screens:** Consume translations and support RTL

---

## 🌍 Internationalization: How It Works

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

## Sequence Diagram

This sequence diagram outlines the exact implementation steps taken by the developer:

![Sequence Diagram](./diagrams/sequence.png)

---

## 🚀 Setup and Running the Project

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version ^3.7.2)
- [Git](https://git-scm.com/downloads)
- [Firebase account](https://firebase.google.com/)
- A code editor (VS Code, Android Studio, etc.)

### Clone from GitHub

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/bmifirebase.git
   cd bmifirebase
   ```

### Firebase Setup

1. Create a new Firebase project at [firebase.google.com](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password)
3. Create a Cloud Firestore database
4. Add your app to Firebase (Android, iOS, Web)
   - For Android: Download `google-services.json` to `android/app/`
   - For iOS: Download `GoogleService-Info.plist` to `ios/Runner/`
   - For web: Add the Firebase configuration in `web/index.html`
5. Set up Firebase configuration files:

   - Copy `firebase_options_example.dart` to `firebase_options.dart` and update with your actual Firebase values
   - Copy `firebase.json.example` to `firebase.json` and update with your settings
   - Copy `google-services.json.example` to `android/app/google-services.json` (for Android) and update with actual values

6. Generate Firebase options file (if needed):
   ```bash
   flutterfire configure
   ```

### Project Setup

1. Install dependencies:

   ```bash
   flutter pub get
   ```

2. Generate localization files:
   ```bash
   flutter gen-l10n
   ```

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

## 📋 Publishing to GitHub

1. Create a new repository on GitHub
2. Initialize Git in your local project (if not already initialized):

   ```bash
   git init
   ```

3. Before pushing to GitHub, make sure sensitive files are excluded:

   The repository includes example configuration files with placeholder values:

   - `lib/firebase_options_example.dart`
   - `firebase.json.example`
   - `android/app/google-services.json.example`

   The `.gitignore` file is configured to exclude the actual configuration files:

   - `lib/firebase_options.dart`
   - `firebase.json`
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
   - `macos/Runner/GoogleService-Info.plist`

4. Add all files to staging:

   ```bash
   git add .
   ```

5. Commit the changes:

   ```bash
   git commit -m "Initial commit"
   ```

6. Add the remote GitHub repository:

   ```bash
   git remote add origin https://github.com/yourusername/bmifirebase.git
   ```

7. Push to GitHub:
   ```bash
   git push -u origin master
   ```

> **IMPORTANT:** Never commit your actual Firebase credentials to a public repository. The example files with placeholders are safe to push, but the actual configuration files containing API keys and credentials should remain local only.

---

![Process Diagram](./diagrams/process.png)
