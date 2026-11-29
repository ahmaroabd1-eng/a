# القيادة عبدو | WhatsApp Number Defender

Flutter Android app with a premium black-and-gold RTL interface.

## Features in this starter release
- Add and locally save phone-number case records
- Attach evidence images from the gallery (copied into app storage)
- View and delete records
- Prepare and copy a factual report draft
- Export an individual case record as PDF and share it
- In-app responsible-reporting guidance

## Build an APK locally
1. Install Flutter SDK and Android Studio (including Android SDK).
2. Open a terminal in this folder.
3. Run:
   ```bash
   flutter create . --platforms=android --org com.alqiyada
   flutter pub get
   flutter build apk --release
   ```
4. The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Build an APK without installing Flutter on your computer
A GitHub Actions workflow is included at `.github/workflows/build-apk.yml`.
1. Create a new GitHub repository and upload the contents of this folder.
2. Open the repository's **Actions** tab.
3. Select **Build Android APK**, then choose **Run workflow** (or push to `main`).
4. When the run finishes, open it and download the artifact named `alqiyada-abdo-release-apk`.

## Important
This app is independent and is not affiliated with WhatsApp or Meta. It does not submit reports automatically or generate mass reports. Case data is stored locally on the device in this version. Use reporting tools only for genuine, documented abuse.
