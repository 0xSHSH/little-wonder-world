# Validate a checkout

Use Flutter 3.32.8 and run the following in the repository root.

    flutter doctor -v
    flutter pub get
    flutter analyze
    flutter test
    flutter build bundle

For Android, use the Android SDK with API 35 and JDK 17. Run flutter build apk --debug. Install the result on a test device and check all worlds, games, narration, app backgrounding, parental gate and erase controls offline.

For iOS, use macOS with Xcode and CocoaPods. Run flutter build ios --release --no-codesign for compilation. Use a configured Apple developer team in Runner.xcworkspace to sign for device testing or distribution.

For signed Android releases, keep android/key.properties local. Set storeFile to the absolute keystore path and provide storePassword, keyAlias and keyPassword. Verify the signing certificate before any upload. Never commit signing material.

The Mobile checks workflow also runs builds from a clean checkout. Confirm the run belongs to the commit under review.
