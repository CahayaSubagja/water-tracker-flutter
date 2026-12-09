# Water Tracker

A simple Flutter app for recording water intake. It has a daily goal of 2,000 ml, a weekly chart and a monthly calendar. The app works offline and stores the drink history on the device.

## Features for the final project

| Required concept | Implementation |
| --- | --- |
| Navigation | Daily, Weekly and Monthly tabs, input modal and delete dialog using Navigator |
| Forms | Form, TextFormField, GlobalKey and amount validation in input_screen.dart |
| State Management | StatefulWidget and setState in main.dart and the screens |
| Dynamic ListView | ListView.builder for the daily history and date selector |
| Local Storage | SharedPreferences and JSON in drink_storage.dart |
| CRUD | Add a drink, read history, edit amount/time and delete with confirmation |
| LayoutBuilder (optional) | Responsive maximum content width in main.dart |

## How to run in VS Code

1. Extract the ZIP. Open the `water-tracker-flutter-main` folder (the one with `pubspec.yaml`) in VS Code.
2. Install the Flutter and Dart VS Code extensions and a Flutter SDK (Dart 3.8 or newer). Android builds need Android Studio/Android SDK and a matching Flutter/Gradle setup. Run `flutter doctor -v` to check.
3. Open Terminal > New Terminal and run:

```sh
flutter pub get
flutter devices
flutter run -d chrome
```

For Android, start an emulator in Android Studio or connect a phone with USB debugging. Select the Android device in VS Code and press F5, or use `flutter run -d DEVICE_ID` with the ID from `flutter devices`.

Browser storage and Android storage are separate. To check persistence in Chrome across development sessions, use a fixed port (`flutter run -d chrome --web-port=8080`) and the same browser profile/origin; for the real demo, test on Android.

## Check before submitting

```sh
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

The release APK should be at `build/app/outputs/flutter-apk/app-release.apk`. Copy it and name the copy `WaterTracker.apk`. Install and test the actual APK on an Android device before submission. The original Android release configuration uses the debug signing key for local/classroom demos; this is not a production signing setup.

The original project uses AGP 9.1.0 and Gradle 9.3.1. Prefer the same Flutter SDK used by the original project or a compatible newer SDK. If the Android toolchain is incompatible with your installed Flutter SDK, back up the project and regenerate Android scaffolding with that SDK (move the `android` folder outside the project first, then run `flutter create --platforms=android --org com.example .`). Check the app ID and label afterward. Do not do this unless there is a toolchain error.

## Demo checklist

- Open all three tabs.
- Tap Drink, enter 0, confirm the form rejects it.
- Enter 300 ml and save. Check the total and history.
- Edit it to 500 ml. Check the total and the weekly/monthly recap.
- Add another entry. Pick an older date and record a drink for that day.
- Fully close and reopen the Android app. Check that the drinks are still there.
- Delete an entry, try Cancel, then confirm Delete. Reopen the app and check the deletion persists.

## Update the existing GitHub repository

Use the original Git clone, or clone the existing repository into a new folder. Pull the latest changes before copying the updated files. Copy the contents of this ZIP's project folder into the clone, overwriting the matching project files, but keep the clone's hidden `.git` folder. Do not overwrite other teammates' new changes without reviewing them. Run `flutter pub get` to regenerate/update `pubspec.lock` and then:

```sh
git status
git add .
git diff --cached --stat
git commit -m "Add forms, local storage and CRUD features"
git push origin HEAD
```

If you are not on the submission branch, open a pull request to the correct branch (usually main). Do not force push. Make the repository public for submission, and verify the link in an incognito window. Never commit signing keys, local.properties or the build directory.

Submit the public GitHub repository URL and `WaterTracker.apk` separately.

## Code structure

- `lib/main.dart`: navigation and shared state, add/edit/delete, save/load.
- `lib/models/drink_entry.dart`: amount, time and JSON conversion.
- `lib/services/drink_storage.dart`: device storage.
- `lib/screens/home_screen.dart`: daily history and edit/delete buttons.
- `lib/screens/input_screen.dart`: add/edit form and validation.
- `lib/screens/weekly_screen.dart`: weekly recap.
- `lib/screens/monthly_screen.dart`: monthly recap.
- `test/widget_test.dart`: storage and UI feature tests.

The project was updated by source inspection. Flutter and Android SDK were not available in the editing environment, so the analyzer, tests and APK build still need to be run on your computer. The old dependency lockfile was omitted because the dependency list changed; `flutter pub get` creates a fresh lockfile which should be committed.

## Android-sized UI preview

On a wide browser window, LayoutBuilder shows a centered phone-style frame with a 390 logical-pixel content width and a maximum outer height of 844. On narrow screens, the app fills the available space without a decorative frame. The add/edit sheet is also limited to 390 logical pixels. Run `flutter run -d chrome` to preview. The CRUD, forms, and storage logic remains the same. This is a responsive preview, not an Android emulator.
