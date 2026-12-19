#!/usr/bin/env bash
#
# One gate for the package: docs, sizes, security, format, lint, macOS tests and iOS build.
# Usage: ./Scripts/verify.sh            (exit 0 = everything passes)
#
set -uo pipefail
cd "$(dirname "$0")/.."
export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"

fail=0
step() { printf '\n== %s ==\n' "$1"; }
fail_step() { printf 'FAIL: %s\n' "$1"; fail=1; }

step "AGENTS.md length"
lines=$(wc -l < AGENTS.md | tr -d ' ')
if [ "$lines" -le 75 ]; then
    echo "AGENTS.md: $lines lines (limit 75)"
else
    echo "AGENTS.md: $lines lines, limit is 75"
    fail_step "AGENTS.md length"
fi

step "File size limits"
./Scripts/check-file-size.sh || fail_step "check-file-size.sh"

step "Security audit"
./Scripts/security-audit.sh || fail_step "security-audit.sh"

step "SwiftFormat"
if command -v swiftformat > /dev/null 2>&1; then
    swiftformat --lint Sources || fail_step "swiftformat --lint Sources"
    swiftformat --lint Tests || fail_step "swiftformat --lint Tests"
else
    echo "warning: swiftformat is not installed, skipping"
fi

step "SwiftLint"
if command -v swiftlint > /dev/null 2>&1; then
    swiftlint lint --strict || fail_step "swiftlint lint --strict"
else
    echo "warning: swiftlint is not installed, skipping"
fi

mkdir -p build
step "macOS build and tests"
log="build/verify-macos.log"
if swift test > "$log" 2>&1; then
    echo "MACOS TESTS SUCCEEDED, log: $log"
    grep -E "Test run with|Suite .* passed" "$log" | tail -5
else
    echo "MACOS TESTS FAILED, log: $log"
    grep -E "error:|failed|recorded an issue" "$log" | sort -u | head -20
    fail_step "macOS build and tests"
fi

step "iOS generic build"
ios_log="build/verify-ios.log"
if xcodebuild -scheme Blobs -destination 'generic/platform=iOS' \
    -derivedDataPath build/verify-derived-ios \
    -configuration Debug CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO build > "$ios_log" 2>&1; then
    echo "BUILD SUCCEEDED (iOS), log: $ios_log"
    grep -E "warning:" "$ios_log" | grep -v appintentsmetadataprocessor | sort -u | head -10
else
    echo "BUILD FAILED (iOS), log: $ios_log"
    grep -E "error:" "$ios_log" | sort -u | head -20
    fail_step "iOS build"
fi

printf '\n== Result ==\n'
if [ "$fail" -eq 0 ]; then
    echo "verify.sh: all checks passed"
else
    echo "verify.sh: failures above"
fi
exit "$fail"
