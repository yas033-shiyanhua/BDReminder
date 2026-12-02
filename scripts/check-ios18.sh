#!/bin/bash
# Compile against iOS 18 without changing the project's deployment target.
set -euo pipefail

project_root="$(cd "$(dirname "$0")/.." && pwd)"
build_dir="$(mktemp -d "${TMPDIR:-/tmp}/BDReminder-iOS18.XXXXXX")"
echo "Build output: $build_dir"
echo "This checks compilation only; it does not test App functionality."

set +e
xcodebuild \
  -project "$project_root/BDReminder.xcodeproj" \
  -scheme BDReminder \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$build_dir/DerivedData" \
  IPHONEOS_DEPLOYMENT_TARGET=18.0 \
  CODE_SIGNING_ALLOWED=NO \
  build > "$build_dir/build.log" 2>&1
build_status=$?
set -e

if [ "$build_status" -eq 0 ]; then
  echo "PASS: App builds with an iOS 18.0 deployment target."
else
  echo "FAIL: inspect the compiler errors below and the full log."
  /usr/bin/grep -n 'error:' "$build_dir/build.log" || true
fi
echo "Full log: $build_dir/build.log"
exit "$build_status"
