#!/usr/bin/env bash
set -euo pipefail
# A Flutter SDK is required to generate build/web. Do NOT deploy the legacy
# compiled build from Bruno's repository as a substitute for these sources.
if ! command -v flutter >/dev/null 2>&1; then
  FLUTTER_HOME="${TMPDIR:-/tmp}/flutter-sdk"
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
    git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi
flutter --version
flutter config --enable-web
# Generate missing standard Flutter platform metadata only; preserves lib/.
flutter create --platforms web --project-name beat_therapeutics_website .
flutter pub get
flutter build web --release --base-href /
# NOTE: do NOT copy web/admin — it's served by api/admin.js (serverless function)
# otherwise the static file takes priority over the rewrite rule.
