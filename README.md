# Little Wonder World

[![Mobile checks](https://github.com/0xSHSH/little-wonder-world/actions/workflows/mobile.yml/badge.svg?branch=main)](https://github.com/0xSHSH/little-wonder-world/actions/workflows/mobile.yml) · [Try the Android build](#try-the-android-build) · [Parent controls](#parent-controls) · [Run from source](#run-from-source)

An offline game for children ages **1–5**. Drag a cloud over a sprout to grow a flower, feed a hungry fox, or tap a row of flowers to play a tune. Five worlds offer free play and eight short activities, with English narration and captions. No account, ads or in-app purchases.

| Sunny Meadow | Animal Forest | Ocean | Space | Creative Land |
|:---:|:---:|:---:|:---:|:---:|
| ![Sun, cloud and three sprouts](docs/images/meadow.png) | ![Bear, fox and rabbit among the trees](docs/images/forest.png) | ![Colorful fish above a sandy seabed](docs/images/ocean.png) | ![Rocket, planets, moon and stars](docs/images/space.png) | ![Stamp canvas and picture palette](docs/images/creative.png) |

## Try the Android build

1. Sign in to GitHub with access to this repository. Open the [tested build for e2ab001](https://github.com/0xSHSH/little-wonder-world/actions/runs/50511084746) or the [latest successful Mobile checks run](https://github.com/0xSHSH/little-wonder-world/actions/workflows/mobile.yml?query=branch%3Amain+is%3Asuccess).
2. Under **Artifacts**, download **little-wonder-world-debug**. Extract the ZIP and open **app-debug.apk** on an Android device.
3. If Android asks for permission to install from the file manager, allow it for this installation and switch it off afterward.

The APK is a debug build for testing. GitHub keeps artifacts for a limited time. If the download has expired, run **Mobile checks** again or build locally. The iOS job checks compilation without signing. Installing on an iPhone requires a signed build from Xcode.

## Explore the worlds

Tap the intro to dismiss it. Choose a picture on the home screen, then tap or drag objects in the scene. The buttons at the **top left** open activities. The **house** returns to the world picker. In an activity, tap the **speaker** to hear the prompt again.

| Home icon | Try this in free play | Activities |
|---|---|---|
| ☀️ Sunny Meadow | Move the cloud over the sprouts to water them. | Find the animal · Color match |
| 🐻 Animal Forest | Tap the animals and shake the trees. | Feed the animal · Memory friends |
| 🐟 Ocean | Tap open water to make bubbles and drag the shell. | Shape builder |
| 🚀 Space | Move the rocket and tap the stars and planets. | Count the stars |
| 🦋 Creative Land | Pick a stamp, tap the canvas and move the picture. | Build a house · Music garden |

<details>
<summary><strong>View the home screen and all eight activities</strong></summary>

| Choose a world | Find the animal | Color match |
|:---:|:---:|:---:|
| ![Five illustrated world buttons and the parent lock](docs/images/home.png) | ![Animals to choose from after hearing a prompt](docs/images/find.png) | ![Fruit above two colored baskets](docs/images/color.png) |
| Tap a picture to enter a world. | Tap the animal you hear. | Drag the fruit to its basket. |

| Feed the animal | Memory friends | Shape builder |
|:---:|:---:|:---:|
| ![A hungry animal with a choice of food](docs/images/feed.png) | ![Face-down cards with stars on the backs](docs/images/memory.png) | ![Bright shapes and their silhouettes](docs/images/shape.png) |
| Drag food to the animal. | Turn over cards to find pairs. | Fit each shape into its outline. |

| Count the stars | Build a house | Music garden |
|:---:|:---:|:---:|
| ![Yellow stars on a purple sky](docs/images/count.png) | ![House outline and a tray of building pieces](docs/images/house.png) | ![Five musical flowers with playback controls](docs/images/music.png) |
| Tap each star and count along. | Add a roof, door and windows. | Play a tune and listen back. |

These images were rendered from the Flutter screens at 412 × 840 logical pixels. The examples can change between rounds.

</details>

## Parent controls

Hold the **lock** in the bottom-right corner of the home screen for **two seconds**, then answer the arithmetic question.

- **Session length** defaults to unlimited. Choose 5, 10, 15, 20 or 30 minutes. Only foreground play counts toward the limit.
- **Difficulty** adjusts after consecutive easy or difficult rounds in supported games. Select level 1, 2 or 3 to keep it fixed.
- **Sound and accessibility** include separate master, voice, music and effects controls, reduced motion and high contrast.
- **Progress** shows play time, worlds visited and activity counts. Choose **Erase progress only** to keep preferences or **Erase all data and settings** to reset both.

Settings and play counts stay in local preferences. Device backups may include them. The parent area includes offline privacy and support information. English is the currently available language.

## Run from source

Use **Flutter 3.32.8** with the committed lockfile. For Android, install JDK 17 and Android SDK 35. For iOS, use macOS with Xcode and CocoaPods. Both platform projects are included.

```bash
git clone https://github.com/0xSHSH/little-wonder-world.git
cd little-wonder-world
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

### Check changes and build

| Command | What it does |
|---|---|
| `flutter analyze` | Checks Dart code and lint rules. |
| `flutter test` | Runs logic, widget, audio, asset and parental control tests. |
| `flutter build apk --debug` | Creates `build/app/outputs/flutter-apk/app-debug.apk`. |
| `flutter build ios --release --no-codesign` | Checks the iOS release build on macOS without signing. |

The [Mobile checks workflow](.github/workflows/mobile.yml) runs on pushes and pull requests. See the [validation guide](docs/VALIDATION.md) for local builds and signing.

### Where to make changes

| Folder | Contents |
|---|---|
| [Worlds](lib/worlds) and [game](lib/game) | World and activity mapping, interactive Flame scenes and session timer |
| [Mini-games](lib/minigames) and [logic](lib/logic) | Activity screens, round rules and difficulty changes |
| [Art](lib/art) and [UI](lib/ui) | Dart illustrations, characters, navigation and shared controls |
| [Audio](lib/audio) and [assets](assets/audio) | Playback, generated effects, 68 English voice clips and a 36-second music loop |
| [Parent area](lib/parent) and [settings](lib/settings) | Adult check, controls and local persistence |
| [Localization](lib/localization) and [tests](test) | English strings, prompt checks and automated tests |

Narration was generated with [Piper’s LJSpeech medium voice](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ljspeech/medium). The app plays bundled MP3s offline and synthesizes character sounds, effects and notes on the device. See [asset notes](docs/ASSETS.md).

## Before store release

Verify app identifiers, configure release signing outside source control and test on physical phones and tablets. Check narration, accessibility, parental controls and session limits. Review and publish the privacy and support pages, then pass their HTTPS addresses using `--dart-define=PRIVACY_URL=...` and `--dart-define=SUPPORT_URL=...`. Complete the [release checklist](docs/CHECKLISTS.md) before submission.

[MIT license](LICENSE)


---

If you found this repository useful, you can support [Shanmukh Sharma’s open-source work](https://buymeacoffee.com/shanmukhsharma).

[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=flat-square&logo=buymeacoffee&logoColor=000000)](https://buymeacoffee.com/shanmukhsharma)
