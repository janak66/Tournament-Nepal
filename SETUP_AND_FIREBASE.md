# Tournament Nepal — Setup & Firebase Production Guide

## 1. Running in Demo Mode (Default)
By default, `AppConfig.isDemoMode` in `lib/core/config/app_config.dart` is `true`.
This runs a full reactive in-memory backend (`DemoRepository`) with all 30+ screens, wallet ledger, tournament registration, contest creation/approval, and admin dashboard working immediately.

**Demo Accounts:**
- **Player**: `shadow@tournamentnepal.com` / `Demo@123`
- **Admin**: `admin@tournamentnepal.com` / `Admin@123`

Run on Android after installing Flutter SDK:
```bash
flutter pub get
flutter test
flutter run
```

---

## 2. Connecting a Real Firebase Project
1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** (Email/Password), **Cloud Firestore**, **Firebase Storage**, **Cloud Messaging**, and **Cloud Functions**.
3. Install FlutterFire CLI & configure Android:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Place `google-services.json` in `android/app/google-services.json`.
4. Uncomment the `com.google.gms.google-services` plugin in:
   - `android/settings.gradle`
   - `android/app/build.gradle`
5. Deploy Security Rules, Indexes, and Cloud Functions:
   ```bash
   cd functions && npm install && npm run build && cd ..
   firebase deploy --only firestore,storage,functions
   ```
6. Grant Administrator custom claim (`admin: true`) to your admin UID via Firebase Admin SDK (never via a user-editable Firestore field):
   ```js
   await admin.auth().setCustomUserClaims(ADMIN_UID, { admin: true });
   ```
7. Run the app with `DEMO_MODE=false` (or update `AppConfig.isDemoMode`):
   ```bash
   flutter run --dart-define=DEMO_MODE=false
   ```

## 3. Payment Integration Notes (eSewa & Khalti)
- This project implements a **manual payment verification workflow** out of the box: users send NPR to the admin-configured eSewa/Khalti ID, attach a reference code/screenshot, and an administrator verifies and credits the wallet ledger server-side.
- Never store eSewa/Khalti secret keys inside the Flutter client. For automated eSewa/Khalti verification, add server-side verification endpoints inside `functions/src/index.ts` using Firebase Secret Manager (`defineSecret`).
