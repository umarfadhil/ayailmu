#!/bin/bash
set -euo pipefail

# Xcode Cloud checks out source without the generated static iOS framework.
repo_root="$(cd "$(dirname "$0")/../.." && pwd)"
core_dir="$repo_root/ios/SharedLearningCore"

if [[ -z "${JAVA_HOME:-}" || ! -x "$JAVA_HOME/bin/java" ]]; then
  if jdk_home="$(/usr/libexec/java_home -v 21 2>/dev/null)"; then
    export JAVA_HOME="$jdk_home"
  else
    brew_bin="$(command -v brew || true)"
    if [[ -z "$brew_bin" && -x /opt/homebrew/bin/brew ]]; then
      brew_bin=/opt/homebrew/bin/brew
    fi
    if [[ -z "$brew_bin" ]]; then
      echo "JDK 21 or Homebrew is required to build the AyaIlmu shared core." >&2
      exit 1
    fi
    HOMEBREW_NO_AUTO_UPDATE=1 "$brew_bin" install openjdk@21
    export JAVA_HOME="$("$brew_bin" --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
  fi
fi
export PATH="$JAVA_HOME/bin:$PATH"

# Reuse the checked-in Gradle 8.14.3 wrapper without running the Android build.
# Gradle resolves Kotlin/Native 2.2.20 from this module's pinned plugin version.
# Leave DEVELOPER_DIR unchanged so Gradle and Xcode use the same selected SDK.
gradle=(/bin/sh "$repo_root/android/gradlew" -p "$core_dir" --no-daemon --max-workers=2 -Dorg.gradle.jvmargs=-Xmx1536m)
case "${CI_XCODEBUILD_ACTION:-}" in
  archive)
    "${gradle[@]}" linkReleaseFrameworkIosArm64
    test -f "$core_dir/build/bin/iosArm64/releaseFramework/AyaIlmuSharedLearning.framework/AyaIlmuSharedLearning"
    ;;
  *)
    # The build workflow can invoke either a device build or simulator tests.
    "${gradle[@]}" linkDebugFrameworkIosArm64 linkDebugFrameworkIosSimulatorArm64 linkReleaseFrameworkIosArm64 linkReleaseFrameworkIosSimulatorArm64
    ;;
esac
