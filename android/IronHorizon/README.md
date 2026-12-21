# Iron Horizon — Android build

The Android application is a WebView host for the same Iron Horizon game shipped on the web.

## Source of truth

The production game source lives at the repository root:

- index.html
- city-expansion.js
- gameplay-systems.js
- regional-world-simulation.js
- vendor/three.min.js

The matching files under app/src/main/assets/ are synchronized copies. The root GitHub Actions workflow compares them byte-for-byte before building the APK. Update the root source first, then synchronize the Android assets in the same pull request.

## Local validation

From the repository root:

    npm install
    npx playwright install --with-deps chromium
    npm run test:regional
    npm run test:browser

## Android requirements

- JDK 17
- Android SDK Platform 35
- Android Build Tools 35.0.0
- Gradle 8.10.2

Build a debug APK from the repository root:

    gradle -p android/IronHorizon assembleDebug --no-daemon

APK output:

    android/IronHorizon/app/build/outputs/apk/debug/app-debug.apk

## Automated validation and artifact

The root workflow .github/workflows/android-production.yml runs JavaScript syntax checks, regional simulation tests, a headless Chromium gameplay/save smoke test, Android asset parity checks, and a debug APK build. Successful runs upload iron-horizon-debug-apk as a 14-day GitHub Actions artifact.

## Current release limitations

A successful CI build proves compilation and automated checks only. It does not prove performance or compatibility on every physical Android device. Before a public production release, complete real-device WebView/WebGL testing, long-session memory/performance checks, save migration testing with real player saves, release signing, application identity review, privacy review, and third-party license review.

The CI artifact is a debug APK, not a signed Play Store release.
