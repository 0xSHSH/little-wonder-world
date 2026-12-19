# Platform configuration
`tool/bootstrap.sh` runs `tool/patch_platforms.py`, which applies items 1-4 (Android) and the portrait/full-screen keys (iOS) below. It was written without access to a real `flutter create` template: CHECK `git diff` and the merged manifest yourself.

# Manual platform configuration (after tool/bootstrap.sh)

## Android: android/app/src/main/AndroidManifest.xml
1. Add `xmlns:tools="http://schemas.android.com/tools"` to the <manifest> tag.
2. Remove the advertising-ID permission that some dependencies add:
   `<uses-permission android:name="com.google.android.gms.permission.AD_ID" tools:node="remove"/>`
3. Do NOT add INTERNET (Flutter adds it only to debug/profile builds for hot reload).
4. Optional: android:screenOrientation="portrait" on the activity.
5. Verify the final merged permissions: `./gradlew :app:processReleaseManifest` then inspect the merged manifest. Expect no dangerous permissions.

## iOS: ios/Runner/Info.plist
- UISupportedInterfaceOrientations: portrait only. UISupportedInterfaceOrientations~ipad: portrait; UIRequiresFullScreen = true.
- Do not add any usage-description keys (camera, mic, location, tracking). Do not add NSUserTrackingUsageDescription.
- App Store Connect: Age Rating > Made for Kids, age band "5 and under".
- App Privacy: "Data Not Collected" only if still true at submission (re-audit dependencies).

## Identifiers
Org in tool/bootstrap.sh is com.littlewonderworld, giving com.littlewonderworld.little_wonder_world. NEEDS HUMAN ACTION: choose a domain you own and verify the ID is free in both stores before the first upload. IDs cannot be changed afterwards.

## Audio notes (NEEDS HUMAN ACTION: verify on device)
audioplayers plays generated sounds from memory (BytesSource). Check that it does not stop other apps' audio unexpectedly (Android audio focus, iOS audio session category) and that sounds respect the silent switch the way you want. If needed configure AudioContext in lib/audio/audio_backend.dart.
Minimum Flutter 3.27 (uses Color.withValues). Run `flutter pub get`, then pin the versions it resolves.
