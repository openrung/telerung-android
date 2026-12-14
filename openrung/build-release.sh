#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
# Builds and signs the TeleRung release APK (arm64).
#
# Needs ~/.config/openrung/telegram-beta/telegram.properties with api_id and api_hash
# (from https://my.telegram.org/apps), and the signing key in the environment:
#   OPENRUNG_SIGNING_KEYSTORE, OPENRUNG_SIGNING_ALIAS,
#   OPENRUNG_SIGNING_STORE_PASSWORD, OPENRUNG_SIGNING_KEY_PASSWORD
set -eu
umask 077
cd "$(dirname "$0")/.."
if [ ! -s "$HOME/.config/openrung/telegram-beta/telegram.properties" ]; then
    echo "Missing ~/.config/openrung/telegram-beta/telegram.properties. See openrung/README.md." >&2
    exit 1
fi
: "${OPENRUNG_SIGNING_KEYSTORE:?}" "${OPENRUNG_SIGNING_ALIAS:?}"
: "${OPENRUNG_SIGNING_STORE_PASSWORD:?}" "${OPENRUNG_SIGNING_KEY_PASSWORD:?}"
tools="$ANDROID_HOME/build-tools/36.0.0"
./openrung/build-sdk.sh
./gradlew :TMessagesProj_App:assembleAfatRelease --max-workers=6
apk=TMessagesProj_App/build/outputs/apk/afat/release/app.apk
out=openrung/dist/TeleRung-arm64.apk
mkdir -p openrung/dist
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
"$tools/aapt" dump badging "$apk" > "$work/metadata"
grep -q "^package: name='org.telegram.messenger.telerung'" "$work/metadata"
if grep -q '^application-debuggable' "$work/metadata"; then
    echo "Refusing to sign a debuggable APK" >&2
    exit 1
fi
unzip -tq "$apk" lib/arm64-v8a/libgojni.so
"$tools/apksigner" sign --ks "$OPENRUNG_SIGNING_KEYSTORE" --ks-key-alias "$OPENRUNG_SIGNING_ALIAS" \
    --ks-pass env:OPENRUNG_SIGNING_STORE_PASSWORD --key-pass env:OPENRUNG_SIGNING_KEY_PASSWORD \
    --out "$work/signed.apk" "$apk"
"$tools/apksigner" verify --print-certs "$work/signed.apk" | grep -i 'SHA-256'
mv "$work/signed.apk" "$out"
(cd openrung/dist && shasum -a 256 "$(basename "$out")" > "$(basename "$out").sha256" && cat "$(basename "$out").sha256")
