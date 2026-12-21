# Iron Horizon: Empire at War

Standalone Android 3D strategy development game.

## Included

- Three playable campaign missions
- 19 building types including headquarters and roads
- Five military unit classes
- Ground navigation
- Economy simulation
- Building upgrades
- Research
- Enemy waves
- Day and night
- Local save data
- Android WebView host
- Offline Three.js resources

## Browser testing

From the project root:

    python -m http.server 8080 --directory app/src/main/assets

Open:

    http://localhost:8080

## Android requirements

- Android Studio
- Android SDK Platform 35
- JDK 17
- Gradle 8.10.2

Create a Gradle wrapper if necessary:

    gradle wrapper --gradle-version 8.10.2

Compile a debug APK:

    ./gradlew assembleDebug

Windows:

    gradlew.bat assembleDebug

APK location:

    app/build/outputs/apk/debug/app-debug.apk

## Automated build

The repository includes a GitHub Actions workflow.

Push the extracted folder contents to a GitHub repository.
Open the Actions tab and run the Android build workflow.

Download the APK artifact when compilation succeeds.

## Controls

Drag: pan camera.
Pinch: zoom.
Tap buildings: management.
Tap friendly units: select or deselect.
Army > Move: issue formation movement.
Army > Attack: assault enemy headquarters.

## Development status

This is source code for a development game, not an
independently tested production release.

Known limitations include:

- Simplified combat and navigation
- No unit-to-unit collision avoidance
- No multiplayer
- No cloud saves
- Single active local campaign save slot
- Procedural low-poly graphics
- No professional music or recorded voices
- Android WebView and WebGL compatibility varies by device
- Build and game behavior require testing

Before distributing commercially, verify Android target SDK
requirements, application ID ownership, signing, privacy
requirements, performance and all third-party licenses.

## Third-party licenses

Three.js is distributed under the MIT license.

See:

    app/src/main/assets/THREE-LICENSE.txt
