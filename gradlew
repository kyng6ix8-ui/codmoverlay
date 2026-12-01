#!/bin/sh
# Portable Gradle launcher for Termux, Linux, macOS, and CI.
set -eu

GRADLE_VERSION="8.5"
GRADLE_HOME_DIR="${GRADLE_USER_HOME:-$HOME/.gradle}/manual/gradle-$GRADLE_VERSION"

if command -v gradle >/dev/null 2>&1; then
  exec gradle "$@"
fi

if [ ! -x "$GRADLE_HOME_DIR/bin/gradle" ]; then
  mkdir -p "$(dirname "$GRADLE_HOME_DIR")"
  ARCHIVE="$(mktemp)"
  trap 'rm -f "$ARCHIVE"' EXIT
  if command -v curl >/dev/null 2>&1; then
    curl -fL --retry 3 "https://services.gradle.org/distributions/gradle-$GRADLE_VERSION-bin.zip" -o "$ARCHIVE"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "$ARCHIVE" "https://services.gradle.org/distributions/gradle-$GRADLE_VERSION-bin.zip"
  else
    echo "curl or wget is required to download Gradle." >&2
    exit 1
  fi
  if command -v unzip >/dev/null 2>&1; then
    unzip -q "$ARCHIVE" -d "$(dirname "$GRADLE_HOME_DIR")"
  else
    echo "unzip is required to extract Gradle." >&2
    exit 1
  fi
fi

exec "$GRADLE_HOME_DIR/bin/gradle" "$@"
