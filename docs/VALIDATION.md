# Local validation procedure (fresh machine)

Nothing here has been run by the author. Expect some first-run errors; the goal is to find them quickly.
Do the steps IN ORDER and stop at the first failing step: later steps depend on earlier ones.

## 0. Prerequisites
- macOS, Linux or Windows. iOS builds need a Mac with Xcode. Android needs Android Studio (SDK + an emulator) or a USB-debugging phone.
- Python 3 (used by the bootstrap's platform patch). On Windows use `python` instead of `python3`.
- git (Flutter's installer needs it).

## 1. Install Flutter and check the version
```
git clone https://github.com/flutter/flutter.git -b stable ~/flutter     # or download the stable SDK zip
export PATH="$HOME/flutter/bin:$PATH"                                   # Windows: add flutter\bin to PATH
flutter --version
flutter doctor -v
```
Required: Flutter >= 3.27.0 (Dart >= 3.6). If older: `flutter upgrade`. Fix `flutter doctor` items for the platform you will run on (Android licenses: `flutter doctor --android-licenses`).

## 2. Unzip and enter the project
```
unzip little_wonder_world.zip && cd little_wonder_world
```

## 3. Bootstrap (generates android/ios, applies platform config, runs `flutter pub get`)
```
./tool/bootstrap.sh          # Windows without bash: see "Manual bootstrap" below
git init && git add -A && git commit -m baseline   # optional but makes any later diff readable
```
If `flutter pub get` fails with a version-solving error, send it (step 4 is part of bootstrap).

## 5. Static analysis
```
flutter analyze 2>&1 | tee analyze.txt
```
Fix/report ERRORS first (lines starting with `error`). `info` and `warning` lines (style, unused) can wait.

## 6. Tests
```
flutter test 2>&1 | tee test.txt
```
If it fails to compile, that is an analyze error: go back to step 5. Optional single file: `flutter test test/logic_test.dart`.

## 7. Run
```
flutter devices
flutter run -d <device id>          # add -v if something crashes
```
Walk through: intro (touch to dismiss) > each of the 5 worlds (tap and drag everything) > each mini-game to the "Great exploring!" card > hold the small lock 2 s > answer the question > change a setting > set a 5-minute session limit.

## Manual bootstrap (Windows / no bash)
```
flutter create --org com.littlewonderworld --project-name little_wonder_world --platforms android,ios .
git checkout -- pubspec.yaml analysis_options.yaml README.md lib/main.dart   # only if flutter create overwrote them (needs git baseline)
del test\widget_test.dart
python tool\patch_platforms.py
flutter pub get
```

## What to send back if something fails
Send, as plain text (not screenshots), for the FIRST failing step only:
1. `flutter --version` (first 3 lines) and your OS.
2. The exact command you ran.
3. **pub get**: the whole output.
4. **analyze**: every line containing `error` (use `grep error analyze.txt`), plus the file and line they point to. If there are more than 30, send the first 30 and the total count.
5. **test**: for each failing test: its name, the failure message, and the first ~15 lines of the stack trace. Also the summary line (`+N -M`). If the test run did not start (compile error), send the analyze errors instead.
6. **run**: the last ~100 lines of the console, any block starting with `EXCEPTION CAUGHT BY`, the device/emulator model and OS version, and what you tapped just before the problem.
7. **Behaviour bugs (no exception)**: which world/game, what you did, what you expected, what happened. A short screen recording helps.
Do not send secrets (keystores, key.properties). Large logs: attach as a .txt file.
