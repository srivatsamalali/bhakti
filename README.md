# Bhakti – Divine Music for a Better Life
> *"Spirituality for Everyone, Everywhere"* • *॥ लोकाः समस्ताः सुखिनೋ ಭವಂತು ॥*

**Bhakti** is a production cross-platform devotional companion built with Flutter for spiritual listeners of all age groups. It brings sacred stotras, sahasranamams, chalisas, Srimad Bhagavatha Mahapurana, daily Bhagavad Gita narration, Vedic Panchanga with a live 12-hour regional clock, living celestial sky gradients, digital 108 Japa Mala, custom Sankalpa tracker, and zero-sign-in instant access.

---

## 🌟 Key Features

### 1. Zero-Sign-In End User Experience & Elder-Friendly Access
- **Instant Access**: No mandatory registration, OTP, phone number, or login required.
- **Sarala Darshana Mode**: High-contrast, large-touch daily devotional tiles for elders with 1-tap spoken audio.
- **Nitya Vidhi**: Guided morning and evening routine combining temple bell, live Panchanga, daily Gita, and stotram playback.
- **Local Persistence**: Favorites, listening history, language, regional clock, font scaling, and playback speed persist locally on device.

### 2. Seven Supported Languages
1. **Kannada (ಕನ್ನಡ)** *(Default)*
2. **English**
3. **Hindi (हिन्दी)**
4. **Tamil (தமிழ்)**
5. **Malayalam (മലയാളം)**
6. **Telugu (తెలుగు)**
7. **Marathi (मराठी)**
- Full dynamic localization with expressive, punctuated native-language narration (`BhagavatamSpeechEngine`). Switch anytime from Home or Settings.

### 3. Vedic Panchanga, 12-Hour Regional Clock & Living Celestial Sky
- **Living Celestial Sky Backdrop**: Top-to-bottom dynamic sky across Dawn Sunrise, Morning/Noon Surya rays, Golden Sunset, Sandhya Twilight, Ekanta Night stars, and Solar/Lunar Eclipse (Grahana) phases.
- **12-Hour Regional Clock**: Live `DD/MM/YYYY` & `hh:mm:ss AM/PM` clock in ASCII numerals that adapts dynamically to device region or 14+ selectable country timezones, paired with live Muhurta countdowns and Solar Horizon arc.
- **Japa Mala & Custom Sankalpa**: 108-bead digital mala with eyes-closed pacer, quarter-mala haptics (`27, 54, 81`), and custom `1–365` day Sankalpa tracker.

### 4. Interactive Devotional Music Player, Bhagavad Gita & Srimad Bhagavatam
- **Complete 335-Adhyaya Srimad Bhagavatam**: Structured across 12 Skandhas with live shloka fetching, continuous Parayana (`0.85x–1.15x`), `2x` Memorize repeat, and saved Skandha/Adhyaya bookmarking.
- **Lock-Screen & Notification Media Controls** for Android and iOS via `JustAudio` + `JustAudioBackground`.
- **Offline Temple & Travel Pack**: One-tap download for offline playback without cellular data.

### 5. In-App Administrator Portal
- **Authenticated Access**: Admin portal secured via **Firebase Authentication** (`Email/Password` accounts managed in Firebase Console).
- **Dashboard**: Real-time stats (Total Songs, Live, Drafts, Categories).
- **Add / Edit Devotional Song**:
  - Title & localized deity metadata.
  - Category and Language assignment.
  - Image cover upload with size/type validation.
  - Audio file upload (MP3/M4A) with streaming validation.
  - Full lyrics and spiritual significance description.
  - One-tap global publishing.
- **Global Content Delivery**: Once published by admin, songs immediately sync to Firebase Firestore & Cloud Storage and appear live for all Android & iOS users without requiring app store updates.

### 5. Monetization & Analytics
- **Google AdMob**: Centralized `AdService` supporting Banner, Native, and Interstitial ads.
- **Spiritual Listening Protection**: Rate-limited ads that never interrupt or disrupt devotional audio playback.
- **Firebase Analytics**: Anonymous tracking of `song_started`, `song_completed`, `song_favorited`, `language_selected`, and `search_used`.

---

## 🏛️ Project Architecture

```
lib/
├── core/
│   ├── constants/            # Colors (Maroon, Saffron, Gold, Cream), AppConstants, Typography
│   ├── localization/         # 5-Language Dictionary & LocalizationsDelegate
│   └── theme/                # Devotional Light and Dark Themes (Accessible Material 3)
├── models/
│   ├── song_model.dart       # Song entity with JSON & Firestore serialization
│   ├── category_model.dart   # Devotional categories (Stotras, Sahasranamam, etc.)
│   └── language_model.dart   # 5 Language definitions (kn, en, hi, ta, ml)
├── services/
│   ├── audio/                # JustAudio + JustAudioBackground service engine
│   ├── firebase/             # Firestore, Storage, and Admin Auth services
│   ├── ads/                  # AdMob banner and interstitial ad service
│   ├── analytics/            # Firebase Analytics tracker
│   ├── cache/                # Media cache calculation & clearing
│   └── preferences/          # SharedPreferences local storage & password hashing
├── repositories/
│   ├── song_repository.dart  # Song querying, search, filtering, and local mapping
│   └── category_repository.dart
├── features/
│   ├── splash/               # Animated spiritual splash screen
│   ├── language/             # Accessible 5-language selection screen
│   ├── home/                 # Hero spiritual banner, recents, popular, categories
│   ├── songs/                # Devotional library, category filter, and song details
│   ├── search/               # Real-time multi-lingual search
│   ├── player/               # Full player, mini player, queue, sleep timer, speed
│   ├── favorites/            # Local zero-login favorites list with "Play All"
│   ├── settings/             # Language switcher, cache clear, legal, admin entry
│   └── admin/                # Admin login, dashboard, add/edit song, category manager
└── main.dart                 # Application entrypoint & MultiProvider setup
```

---

## 🔧 Prerequisites & Toolchain

- **Flutter SDK**: `3.47.9` or higher
- **Dart SDK**: `3.13.4` or higher
- **Android Studio** / **Xcode** (for iOS builds)
- **Java**: JDK 17 or JDK 21

---

## 🚀 Getting Started

### 1. Clone & Install Dependencies
```bash
cd "devotional app"
flutter pub get
```

### 2. Run Automated Tests
```bash
flutter test
```

### 3. Run Locally
```bash
# Run on connected device or simulator
flutter run
```

---

## ☁️ Firebase Configuration

### 1. Create a Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/).
2. Create a project named `bhakti-devotional-app`.
3. Enable **Cloud Firestore**, **Firebase Storage**, and **Firebase Authentication**.

### 2. Download Client Config Files
- **Android**: Download `google-services.json` and place it in `android/app/google-services.json`.
- **iOS**: Download `GoogleService-Info.plist` and place it in `ios/Runner/GoogleService-Info.plist`.

### 3. Deploy Firestore & Storage Security Rules
Install Firebase CLI if not installed (`npm install -g firebase-tools`):
```bash
firebase login
firebase use --add <your-project-id>
firebase deploy --only firestore,storage
```

---

## 🔒 Security Rules

### Firestore Security Rules (`firestore.rules`)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isAdmin() {
      return request.auth != null;
    }

    match /songs/{songId} {
      allow read: if resource == null || resource.data.published == true || isAdmin();
      allow create, update, delete: if isAdmin();
    }

    match /categories/{categoryId} {
      allow read: if true;
      allow create, update, delete: if isAdmin();
    }

    match /admins/{adminId} {
      allow read, write: if isAdmin();
    }
  }
}
```

### Storage Security Rules (`storage.rules`)
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    function isAdmin() {
      return request.auth != null;
    }

    match /songs/{songId}/{allPaths=**} {
      allow read: if true;
      allow write: if isAdmin() && request.resource.size < 50 * 1024 * 1024;
    }
  }
}
```

---

## 🔐 Admin Access & Security

No default admin credentials or secrets are stored in the repository.

- **Production Admin Sign-In**: Create authorized administrator email/password users directly in **Firebase Console → Authentication** and sign in under **Settings → Admin Portal**.
- **Local Debug Testing (Optional)**: For non-release local testing without Firebase Auth, supply temporary credentials at build time via Dart defines:
  ```bash
  flutter run --dart-define=BHAKTI_DEV_ADMIN_USER=<admin_user> --dart-define=BHAKTI_DEV_ADMIN_PASS=<admin_password>
  ```
- **Password Rotation**: Authenticated admins can set or rotate a local override password from **Settings → Admin Portal → Change Admin Password** (stored locally using SHA-256).

---

## 🚀 GitHub Actions CI/CD Pipeline

The project includes an automated, production-grade GitHub Actions CI/CD pipeline configured in [android-ci.yml](file:///.github/workflows/android-ci.yml).

### Workflow Flow

```text
git push origin main
       ↓
GitHub Actions (Android CI)
       ↓
Increment version in pubspec.yaml & commit [skip ci]
       ↓
flutter pub get
       ↓
flutter analyze
       ↓
flutter test
       ↓
Build Release AAB (flutter build appbundle --release)
       ↓
Upload AAB as GitHub Artifact
       ↓
Download AAB from GitHub Actions
       ↓
Manually upload to Google Play Console
```

### Automatic Version Management

Whenever code is pushed to the `main` branch, the CI/CD pipeline automatically increments:
- **PATCH** version by `+1` (increments `versionName`)
- **BUILD NUMBER** by `+1` (increments Android `versionCode`)
- Major and Minor versions remain unchanged.

**Versioning progression:**
```text
1.0.20+23
→ 1.0.21+24
→ 1.0.22+25
→ 1.0.23+26
```

### Pull Requests

For Pull Requests targeting `main`:
- Runs dependency installation (`flutter pub get`), static analysis (`flutter analyze`), and test suite (`flutter test`).
- **No version bump**, **no repository commits**, and **no AAB builds** occur on Pull Requests.

### Downloading the Built AAB

1. Navigate to your repository on **GitHub**.
2. Go to **Actions** → **Android CI**.
3. Select the latest successful workflow run on `main`.
4. Scroll to the **Artifacts** section at the bottom.
5. Download the artifact (e.g., `bhakti-aab-v1.0.21-build24`).
6. Manually upload the downloaded `.aab` file to **Google Play Console** (Internal, Closed, or Production track).

### GitHub Secrets for Android Signing

To build a release-signed AAB in CI, configure these repository secrets under **Settings > Secrets and variables > Actions**:

| Secret Name | Description | Example / Notes |
|---|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded keystore file | `base64 -i upload-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password | Keystore password |
| `ANDROID_KEY_ALIAS` | Key alias in keystore | Key alias |
| `ANDROID_KEY_PASSWORD` | Key password | Key password |

*Note: If signing secrets are omitted, the workflow builds a test bundle using the debug keystore.*

---

## 📜 License & Content Attribution
The Bhakti application architecture and codebase are provided for production deployment. All devotional content, stotras, recordings, and deity imagery should be verified for appropriate distribution rights prior to commercial distribution.
