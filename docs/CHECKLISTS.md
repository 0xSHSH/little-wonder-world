# Release checklists
See README.md and the latest Mobile checks run for build results. Store approval and physical device checks are separate.

## Product / engineering
| Item | Status |
|---|---|
| 5 worlds, 8 mini-games, 4 characters, procedural art, offline audio, localization architecture, parent area | Implemented in code; UNVERIFIED at runtime |
| `flutter analyze` clean | See Mobile checks for this commit |
| `flutter test` passes | See Mobile checks for this commit |
| Static audit (tool/audit.py: imports, brackets, keys, enum coverage, no emoji in UI) | PASS (lint only, not a compiler) |
| Debug APK and unsigned iOS | See Mobile checks. Signed packages pending |
| Low-end Android, iPhone, iPad performance (60 fps target) | NEEDS HUMAN ACTION |
| TalkBack / VoiceOver pass | NEEDS HUMAN ACTION |
| Test with real children | NEEDS HUMAN ACTION |
| Audio and art | Synthetic English voice, original music and launcher icons included. Device review pending |
| Hindi / Marathi / Spanish | NEEDS HUMAN ACTION |

## Apple
| Item | Status |
|---|---|
| Kids category, age band 5 and under | NEEDS HUMAN ACTION (App Store Connect) |
| No third-party analytics/ads/links for children (dependency list reviewed) | PASS in code; re-audit `flutter pub deps` at release |
| Parental gate before links; no purchases | Implemented; UNVERIFIED on device |
| Privacy policy URL + Config.privacyUrl, support URL | NEEDS HUMAN ACTION |
| App Privacy labels (expected: Data Not Collected; confirm after final dependency audit) | NEEDS HUMAN ACTION |
| Info.plist: portrait, UIRequiresFullScreen, no usage strings | NEEDS HUMAN ACTION (PLATFORM_CONFIG.md) |
| Icon, iPhone + iPad screenshots (real captures), metadata (no "For Kids" wording outside Kids category) | NEEDS HUMAN ACTION |
| Signing, archive, TestFlight, review notes (explain the gate) | NEEDS HUMAN ACTION |

## Google Play
| Item | Status |
|---|---|
| Target audience: children (Families); content rating questionnaire | NEEDS HUMAN ACTION |
| Ads declaration: no ads | NEEDS HUMAN ACTION |
| Data safety form (expected: no data collected/shared; confirm) | NEEDS HUMAN ACTION |
| Merged release manifest: no INTERNET, no dangerous permissions, AD_ID removed | NEEDS HUMAN ACTION (verify the merged manifest) |
| Privacy policy URL | NEEDS HUMAN ACTION |
| Keystore, AAB, internal + closed testing (check current account requirements) | NEEDS HUMAN ACTION |
| Icon, feature graphic, phone + tablet screenshots | NEEDS HUMAN ACTION |

## Privacy / child safety
No accounts, ads, analytics, chat, social, purchases, location, camera, mic, contacts: true in code. Local data only: settings and play counts. Privacy policy draft: docs/PRIVACY_POLICY_DRAFT.md (legal review required).
