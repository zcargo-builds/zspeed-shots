#!/usr/bin/env bash
# Drive the ZSpeed app on a booted simulator and capture screenshots.
# Usage: tour.sh <UDID> <OUTDIR> <prefix>
set -uo pipefail
UDID="$1"; OUT="$2"; PREFIX="$3"
mkdir -p "$OUT"

say() { echo "[tour] $*"; }

shot() { # shot <name>
  local name="$1"
  sleep 1
  xcrun simctl io "$UDID" screenshot "$OUT/${PREFIX}-${name}.png" >/dev/null 2>&1
  sips -g pixelWidth -g pixelHeight "$OUT/${PREFIX}-${name}.png" 2>/dev/null | tr '\n' ' '
  echo
}

tap() { idb ui tap --udid "$UDID" "$1" "$2" 2>&1 | tail -1; sleep "${3:-2}"; }
swipe() { idb ui swipe --udid "$UDID" "$1" "$2" "$3" "$4" --duration 0.3 2>&1 | tail -1; sleep 2; }
tree() { idb ui describe-all --udid "$UDID" 2>/dev/null | head -c 20000; }

say "launch"
xcrun simctl launch "$UDID" com.zspeed.app 2>&1 || true
sleep 8
shot 00-launch
say "=== describe-all ==="
tree > "$OUT/${PREFIX}-tree-00.txt" 2>&1 || true
head -c 3000 "$OUT/${PREFIX}-tree-00.txt" 2>/dev/null || true
