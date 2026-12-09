#!/usr/bin/env bash
# Builds calorie-camera.apk from the flat source layout in this repo.
#
# Requirements:
#   - JDK 17 or newer (javac, keytool)
#   - Android SDK build-tools (aapt2, d8, zipalign, apksigner)
#   - Android platform 34 (android.jar)
#
# Usage:
#   ANDROID_HOME=$HOME/Android/Sdk ./build.sh
#
# Optional env vars:
#   BUILD_TOOLS   path to a build-tools version dir   (auto-detected)
#   ANDROID_JAR   path to android.jar                 (auto-detected)
#   KEYSTORE      signing keystore                    (default: release.keystore)
#   KS_ALIAS, KS_PASS  key alias and password         (default: calorie / required)
# If KEYSTORE does not exist, the script builds an unsigned APK.
set -euo pipefail
cd "$(dirname "$0")"

: "${ANDROID_HOME:=${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
BUILD_TOOLS="${BUILD_TOOLS:-$(ls -d "$ANDROID_HOME"/build-tools/* 2>/dev/null | sort -V | tail -1)}"
ANDROID_JAR="${ANDROID_JAR:-$(ls -d "$ANDROID_HOME"/platforms/android-*/android.jar 2>/dev/null | sort -V | tail -1)}"
KEYSTORE="${KEYSTORE:-release.keystore}"
KS_ALIAS="${KS_ALIAS:-calorie}"
: "${KS_PASS:=}"

[ -n "$BUILD_TOOLS" ] || { echo "build-tools not found; set BUILD_TOOLS"; exit 1; }
[ -n "$ANDROID_JAR" ] || { echo "android.jar not found; set ANDROID_JAR"; exit 1; }
echo "build-tools : $BUILD_TOOLS"
echo "android.jar : $ANDROID_JAR"

if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/javac" ]; then
  JAVAC="$JAVA_HOME/bin/javac"
else
  JAVAC="${JAVAC:-javac}"
fi

OUT=build
rm -rf "$OUT"
mkdir -p "$OUT/res/values" "$OUT/res/drawable" "$OUT/assets" "$OUT/classes" "$OUT/dex"

# Stage resources and the web page into the layout aapt2 expects.
cp ic_launcher.xml "$OUT/res/drawable/ic_launcher.xml"
cp styles.xml      "$OUT/res/values/styles.xml"
cp index.html      "$OUT/assets/index.html"

echo "==> resources"
"$BUILD_TOOLS/aapt2" compile --dir "$OUT/res" -o "$OUT/res.zip"
"$BUILD_TOOLS/aapt2" link --auto-add-overlay \
  -o "$OUT/app-unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest AndroidManifest.xml \
  -R "$OUT/res.zip" \
  -A "$OUT/assets" \
  --min-sdk-version 24 --target-sdk-version 34 \
  --version-code 1 --version-name 1.0

echo "==> java"
"$JAVAC" -encoding UTF-8 -source 1.8 -target 1.8 -bootclasspath "$ANDROID_JAR" \
  -d "$OUT/classes" MainActivity.java PhotoProvider.java

echo "==> dex"
"$BUILD_TOOLS/d8" --lib "$ANDROID_JAR" --min-api 24 --output "$OUT/dex" \
  $(find "$OUT/classes" -name '*.class')
( cd "$OUT/dex" && zip -q -X ../app-unsigned.apk classes.dex )

echo "==> align"
"$BUILD_TOOLS/zipalign" -f -p 4 "$OUT/app-unsigned.apk" "$OUT/app-aligned.apk"

if [ -f "$KEYSTORE" ] && [ -n "$KS_PASS" ]; then
  echo "==> sign"
  "$BUILD_TOOLS/apksigner" sign --ks "$KEYSTORE" --ks-key-alias "$KS_ALIAS" \
    --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
    --out "$OUT/calorie-camera.apk" "$OUT/app-aligned.apk"
  "$BUILD_TOOLS/apksigner" verify "$OUT/calorie-camera.apk"
  echo "done: $OUT/calorie-camera.apk"
else
  cp "$OUT/app-aligned.apk" "$OUT/calorie-camera-unsigned.apk"
  echo "no keystore/password given: built $OUT/calorie-camera-unsigned.apk (unsigned)"
fi
