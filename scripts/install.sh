#!/bin/sh

set -eu

MINK_VERSION="${MINK_VERSION:-0.5.0}"
MINK_INSTALL_DIR="${MINK_INSTALL_DIR:-}"

echo "========================================"
echo "        MINK UNIVERSAL INSTALLER"
echo "========================================"
echo
echo "Version: $MINK_VERSION"
echo

OS="$(uname -s 2>/dev/null || echo unknown)"
ARCH="$(uname -m 2>/dev/null || echo unknown)"

case "$OS" in
    Linux)
        PLATFORM="linux"
        ;;
    Darwin)
        PLATFORM="macos"
        ;;
    Android)
        PLATFORM="android"
        ;;
    *)
        PLATFORM="unknown"
        ;;
esac

case "$ARCH" in
    aarch64|arm64)
        MINK_ARCH="arm64"
        ;;
    x86_64|amd64)
        MINK_ARCH="amd64"
        ;;
    armv7l|armv7)
        MINK_ARCH="armhf"
        ;;
    i686|i386)
        MINK_ARCH="i386"
        ;;
    *)
        MINK_ARCH="$ARCH"
        ;;
esac

echo "Platform:     $PLATFORM"
echo "Architecture: $MINK_ARCH"
echo

if [ -n "${TERMUX_VERSION:-}" ]; then
    echo "Termux detected."
    echo
    echo "The official Termux package installation will be:"
    echo
    echo "    pkg install mink"
    echo
    echo "Universal bootstrap is being used instead."
    echo
fi

if [ -z "$MINK_INSTALL_DIR" ]; then
    if [ "$(id -u 2>/dev/null || echo 1)" = "0" ]; then
        MINK_INSTALL_DIR="/usr/local/bin"
    else
        MINK_INSTALL_DIR="$HOME/.local/bin"
    fi
fi

mkdir -p "$MINK_INSTALL_DIR"

BASE_URL="${MINK_RELEASE_URL:-https://github.com/mink-lang/mink/releases/download/v${MINK_VERSION}}"

BINARY="mink-${MINK_VERSION}-${MINK_ARCH}"

TMP_DIR="${TMPDIR:-/tmp}/mink-install-$$"

cleanup() {
    rm -rf "$TMP_DIR"
}

trap cleanup EXIT INT TERM

mkdir -p "$TMP_DIR"

echo "Downloading Mink..."
echo

if command -v curl >/dev/null 2>&1; then
    curl -fL \
        "$BASE_URL/$BINARY" \
        -o "$TMP_DIR/mink"
elif command -v wget >/dev/null 2>&1; then
    wget -O \
        "$TMP_DIR/mink" \
        "$BASE_URL/$BINARY"
else
    echo "Mink error: curl or wget is required."
    exit 1
fi

chmod 755 "$TMP_DIR/mink"

mv "$TMP_DIR/mink" "$MINK_INSTALL_DIR/mink"

echo
echo "Mink installed successfully."
echo

echo "Binary:"
echo "  $MINK_INSTALL_DIR/mink"

echo

case ":${PATH}:" in
    *":$MINK_INSTALL_DIR:"*)
        ;;
    *)
        echo "Add this directory to your PATH:"
        echo
        echo "  export PATH=\"$MINK_INSTALL_DIR:\$PATH\""
        ;;
esac

echo
echo "Try:"
echo
echo "  mink --version"
echo "  mink --help"
echo

