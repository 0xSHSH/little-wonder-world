#!/usr/bin/env bash
# One-time setup. Generates android/ and ios/ with `flutter create`, restores OUR project files
# (flutter create must never replace them), removes the template test, applies child-safety platform
# config, and fetches packages. It deliberately does NOT run analyze/test: run those yourself and
# send me the output (docs/VALIDATION.md).
# Change --org to a domain you own BEFORE the first store upload: the application ID cannot change later.
set -euo pipefail
command -v flutter >/dev/null || { echo "flutter not found on PATH"; exit 1; }
KEEP=(pubspec.yaml analysis_options.yaml README.md .gitignore lib/main.dart)
BK="$(mktemp -d)"
for f in "${KEEP[@]}"; do mkdir -p "$BK/$(dirname "$f")"; cp "$f" "$BK/$f"; done

flutter create --org com.littlewonderworld --project-name little_wonder_world --platforms android,ios .

for f in "${KEEP[@]}"; do cp -f "$BK/$f" "$f"; done          # restore our files
rm -f test/widget_test.dart                                   # template test references a MyApp we do not have
PY=$(command -v python3 || command -v python)
"$PY" tool/patch_platforms.py || echo "patch_platforms reported warnings: read them above"
flutter pub get
echo
echo "Bootstrap finished. Next: flutter analyze   then   flutter test   then   flutter run"
