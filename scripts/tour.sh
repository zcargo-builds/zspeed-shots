#!/usr/bin/env bash
# Drive the ZSpeed app on a booted simulator and capture screenshots.
# Usage: tour.sh <UDID> <OUTDIR> <prefix>
set -uo pipefail
UDID="$1"; OUT="$2"; PREFIX="$3"
mkdir -p "$OUT"
shot() {
  local name="$1"
  sleep "${2:-1}"
  xcrun simctl io "$UDID" screenshot "$OUT/${PREFIX}-${name}.png" >/dev/null 2>&1
  local dims
  dims=$(sips -g pixelWidth -g pixelHeight "$OUT/${PREFIX}-${name}.png" 2>/dev/null | awk '/pixel/{printf "%s ", $2}')
  echo "[shot] ${PREFIX}-${name}.png ${dims}"
}
tree() { idb ui describe-all --udid "$UDID" > "$OUT/${PREFIX}-tree-$1.json" 2>&1 || true; echo "[tree] $1 -> $(wc -c < "$OUT/${PREFIX}-tree-$1.json") bytes"; }
tap() { idb ui tap --udid "$UDID" "$1" "$2" >/dev/null 2>&1; echo "[tap] $1,$2"; sleep "${3:-2}"; }

echo "[tour] launching"
xcrun simctl launch "$UDID" com.zspeed.app 2>&1 || true
sleep 9
shot 01-launch
tree 01
echo "[tour] done"
