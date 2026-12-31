# Bright Star App — FINAL (Parts 1–4 + professional demo features)

A lightweight Flutter learning-app foundation using Provider, SharedPreferences and Google Fonts. Includes Student/Teacher onboarding, board/class selection, subject/chapter folders, teacher publishing demo, test attempt/results, account tools, local saved state, bookmarks, progress, doubts, notifications and a player-style lecture preview.

## Demo login
1. Choose English, Hindi or Bangla.
2. Choose Student or Teacher.
3. Enter any 10-digit phone number.
4. Enter demo OTP: `123456`.
5. Choose CBSE or UP Board and class(es) 6–12.
   - Student: one class.
   - Teacher: multiple classes.

## Run locally
```bash
flutter --version
flutter pub get
flutter run
```
The GitHub Actions workflow uses Flutter `3.22.0`.

## GitHub APK
1. Create a GitHub repository named `bright-star-app`.
2. Extract this ZIP and upload the complete project contents, including the hidden `.github` directory.
3. Commit to the `main` branch.
4. Open **Actions → Build APK**. The workflow runs automatically on push, or use **Run workflow**.
5. Open the completed workflow run and download the `bright-star-apk` artifact.

## Firebase production setup
Firebase packages and the integration structure are included. To activate real Firebase:
1. Create a Firebase project and register the Android app using the exact Android application ID from your Flutter Android project.
2. Add the downloaded `google-services.json` to `android/app/`.
3. Install FlutterFire CLI and run:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. Replace `lib/firebase_options.dart` with the generated file.
5. In `main.dart`, initialize Firebase with `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
6. Replace demo phone verification with `FirebaseAuth.instance.verifyPhoneNumber(...)`, and configure authorized phone numbers / SHA fingerprints in Firebase Console.

Firestore collection plan:
- `users/{uid}`
- `boards/{boardId}`
- `classes/{classId}`
- `subjects/{subjectId}`
- `chapters/{chapterId}`
- `materials/{materialId}`
- `tests/{testId}`
- `results/{resultId}`

Cloud Storage:
- `materials/pdfs/{classId}/{subjectId}/{fileName}`
- `materials/videos/{classId}/{subjectId}/{fileName}`

Set Firestore and Storage security rules before production. Never ship service-account credentials in the mobile app.

## Current demo-mode boundaries (important)
- Teacher PDF/video uploads are local metadata records persisted with SharedPreferences. The demo file picker is a filename dialog; it does not upload binary files.
- Demo downloads mark an item as saved in local app state. Actual binary offline caching needs a file download/storage implementation and real file URLs.
- Phone Files is a sample list and preview; it does not scan device storage or open arbitrary files.
- The calculator is an in-app dialog (not a truly movable/resizable system overlay).
- Video screen is a player-style UI. Actual video playback needs a media source and video-player package.
- PDF reader renders sample chapter text, not arbitrary PDF documents.
- “Mistakes PDF Download” currently shows a demo report confirmation; PDF export needs a PDF generation package.
- Firebase configuration file is a safe setup entry point, not a generated project-specific Firebase configuration. Real OTP is not activated until FlutterFire setup is completed.
- Offline banner is driven by local demo state. A production connectivity listener should update it from `connectivity_plus`.

These boundaries are explicit so the project can build and run in demo mode without pretending unavailable external services are already connected.


## GitHub APK build (Android)

1. Extract this ZIP. Upload **the contents of the extracted folder** to the root of a GitHub repository (do not upload the ZIP as a single file).
2. Keep the repository default branch named `main`, or adjust the workflow trigger if you use another branch.
3. Open **Actions → Build APK → Run workflow**. A push to `main` also starts the workflow automatically.
4. Open the completed workflow run and download the `bright-star-apk` artifact. Extract it to get `app-release.apk`.

The Android project uses application ID `com.brightstar.app`, min SDK 21, target SDK 34, Java/Kotlin JVM 17, Android Gradle Plugin 8.3.2, Kotlin 1.9.22 and Gradle 8.4. The Gradle bootstrap script downloads Gradle on the first build, so the runner needs internet access. The APK is debug-signed for installation/testing; configure a private release keystore before publishing to Google Play.

The existing `.github/workflows/build.yml` and all existing `lib/` source files are retained unchanged. This package has not been compiled in this environment because Flutter/Android SDK are unavailable here; a successful GitHub Actions run is the definitive build verification. Firebase production services also require the project's own Firebase configuration and credentials.
