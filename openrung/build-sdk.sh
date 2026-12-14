#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")"
sdk=${OPENRUNG_SDK:-../../openrung-sdk}
rev=a0ce31991333f5e84f91ae4906f06506cb5a0dd5
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$sdk" archive "$rev" > "$work/source.tar"
tar -xf "$work/source.tar" -C "$work"
module=github.com/openrung/openrung/sdkcore
core=$(cd "$work/binding" && go mod download "$module" && go list -m -f '{{.Dir}}' "$module")
cp -R "$core" "$work/sdkcore"
chmod -R u+w "$work/sdkcore"
cp telegram*.go "$work/sdkcore/"
(cd "$work/sdkcore" && patch hosts.go) < hosts.patch
(
    cd "$work/binding"
    go mod edit -replace="$module=../sdkcore"
    go vet ./...
    go test -race ./...
    if [ "${1:-}" = test ]; then
        go test -race "$module/..."
    else
        go test -race -run '^TestTelegram' "$module"
    fi
)
export OPENRUNG_ANDROID_TARGETS=android/arm64
sh "$work/scripts/build-android.sh"
cp "$work"/dist/*.aar openrung.aar
if [ "${1:-}" = test ]; then
    (cd "$work/android" && ./gradlew :sdk:testDebugUnitTest :sdk:lintRelease :sdk:connectedDebugAndroidTest)
fi
