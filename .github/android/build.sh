#!/usr/bin/env bash
# Builds the Android version of the game without the Godot editor UI.
#
# Needs: GODOT (Godot headless binary), GODOT_ANDROID_SOURCE (android_source.zip
# from the export templates of the same version), JAVA_HOME (JDK 17) and
# ANDROID_HOME (Android SDK).
#
# Writes to build/:
#   PimplePopper-debug.apk              debug-signed, installs next to the store version
#   PimplePopper-release-unsigned.aab   must be signed before it can be uploaded
set -euo pipefail

: "${GODOT:?}" "${GODOT_ANDROID_SOURCE:?}" "${JAVA_HOME:?}" "${ANDROID_HOME:?}"

# Some ad SDKs contain class names that Java can only unpack with a UTF-8 locale.
export LC_ALL=C.UTF-8

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here/../.."

# android/build and export_presets.cfg are ignored by git and may hold local changes.
for path in android/build export_presets.cfg; do
  if [ -e "$path" ]; then
    echo "$path already exists. Move it away first, this script would overwrite it." >&2
    exit 1
  fi
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

echo "::group::Prepare the Android project"
mkdir -p android/build build
touch android/build/.gdignore build/.gdignore
unzip -q "$GODOT_ANDROID_SOURCE" -d android/build
chmod +x android/build/gradlew
cp "$here/export_presets.cfg" export_presets.cfg

# Entries the Google plugins expect in the manifest, see metas.txt. They must stay outside
# the CHUNK_APPLICATION markers, because Godot rewrites everything between those.
cp "$here/google_ids.xml" android/build/res/values/google_ids.xml
sed -i "/<!-- Custom application XML added by add-ons. -->/r $here/manifest_application.xml" android/build/AndroidManifest.xml

# Throwaway key: this build is for testing only and never goes to the store.
"$JAVA_HOME/bin/keytool" -genkeypair -keystore "$work/debug.keystore" \
  -storepass android -keypass android -alias androiddebugkey \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"

# Keep the settings of an installed Godot editor untouched.
export XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data" XDG_CACHE_HOME="$work/cache"
mkdir -p "$XDG_CONFIG_HOME/godot" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
cat > "$XDG_CONFIG_HOME/godot/editor_settings-3.tres" <<EOF
[gd_resource type="EditorSettings" format=2]

[resource]
export/android/android_sdk_path = "$ANDROID_HOME"
export/android/java_sdk_path = "$JAVA_HOME"
export/android/debug_keystore = "$work/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
EOF
echo "::endgroup::"

export_game() { # mode, preset, file
  echo "::group::$2"
  "$GODOT" --path . "$1" "$2" "$3"
  echo "::endgroup::"
  # Godot does not reliably report failed exports through its exit code.
  if [ ! -s "$3" ]; then
    echo "::error::$2: $3 was not created"
    exit 1
  fi
}

export_game --export-debug "Android Debug APK" build/PimplePopper-debug.apk
export_game --export "Android Release AAB" build/PimplePopper-release-unsigned.aab

ls -lh build
