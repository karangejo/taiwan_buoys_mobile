#!/usr/bin/env bash
# Usage: ./run.sh [extra flutter args]
#   ./run.sh --release
#   ./run.sh -d linux   (override to Linux desktop)
#
# Copy dart_defines.json.example → dart_defines.json and fill in your values before first run.
# API_BASE_URL should be http://10.0.2.2:4000 for Android emulator,
# or http://localhost:4000 for Linux desktop.
set -euo pipefail

FLUTTER="${FLUTTER_BIN:-flutter}"
DEFINES_FILE="${DEFINES_FILE:-dart_defines.json}"
EMULATOR_ID="${EMULATOR_ID:-Medium_Phone}"

if [[ ! -f "$DEFINES_FILE" ]]; then
  echo "Error: $DEFINES_FILE not found."
  echo "Copy dart_defines.json.example → dart_defines.json and fill in your values."
  exit 1
fi

# If no -d flag was passed, default to Android and auto-launch the emulator.
if [[ ! " $* " =~ " -d " ]]; then
  if ! "$FLUTTER" devices 2>/dev/null | grep -q "android"; then
    echo "No Android device found — launching emulator '$EMULATOR_ID'..."
    "$FLUTTER" emulators --launch "$EMULATOR_ID"
    echo "Waiting for emulator to boot..."
    until "$FLUTTER" devices 2>/dev/null | grep -q "android"; do
      sleep 2
    done
    echo "Emulator ready."
  fi
  exec "$FLUTTER" run --dart-define-from-file="$DEFINES_FILE" -d android "$@"
fi

exec "$FLUTTER" run --dart-define-from-file="$DEFINES_FILE" "$@"
