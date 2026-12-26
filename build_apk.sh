#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
flutter build apk --release --dart-define-from-file=dart_defines.json "$@"
echo "Tayyor APK: $(pwd)/build/app/outputs/flutter-apk/app-release.apk"
