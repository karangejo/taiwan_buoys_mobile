#!/usr/bin/env bash
# Usage: ./run.sh [extra flutter args]
#   e.g. ./run.sh --release
#        ./run.sh -d chrome
#
# Copy dart_defines.json.example → dart_defines.json and fill in your values before first run.
set -euo pipefail

FLUTTER="${FLUTTER_BIN:-flutter}"
DEFINES_FILE="${DEFINES_FILE:-dart_defines.json}"

if [[ ! -f "$DEFINES_FILE" ]]; then
  echo "Error: $DEFINES_FILE not found."
  echo "Copy dart_defines.json.example → dart_defines.json and fill in your values."
  exit 1
fi

exec "$FLUTTER" run --dart-define-from-file="$DEFINES_FILE" "$@"
