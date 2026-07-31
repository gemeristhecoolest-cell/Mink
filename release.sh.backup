#!/bin/sh

set -eu

ROOT="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"

VERSION="$(cat "$ROOT/VERSION")"

echo "========================================"
echo "     MINK 0.5.0 RELEASE SPRINT"
echo "========================================"
echo
echo "Version: $VERSION"
echo

echo "[1/7] Checking native parity..."

if [ ! -x "$ROOT/mink-native" ]; then
    echo "Native binary missing."
    echo "Run:"
    echo
    echo "  ./build-native.sh"
    exit 1
fi

if [ -x "$ROOT/parity_test.sh" ]; then

    "$ROOT/parity_test.sh"

fi

echo
echo "[2/7] Creating release directories..."

rm -rf "$ROOT/dist/releases"

mkdir -p \
    "$ROOT/dist/releases" \
    "$ROOT/dist/packages"

echo
echo "[3/7] Detecting host..."

OS="$(uname -s)"
ARCH="$(uname -m)"

echo "OS:   $OS"
echo "Arch: $ARCH"

echo
echo "[4/7] Copying native binary..."

case "$ARCH" in
    aarch64|arm64)
        TARGET_ARCH="arm64"
        ;;
    x86_64|amd64)
        TARGET_ARCH="amd64"
        ;;
    armv7l|armv7)
        TARGET_ARCH="armhf"
        ;;
    i686|i386)
        TARGET_ARCH="i386"
        ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

if [ "$OS" = "Linux" ]; then
    TARGET_OS="linux"
elif [ "$OS" = "Android" ]; then
    TARGET_OS="android"
else
    TARGET_OS="unknown"
fi

ARTIFACT="mink-${VERSION}-${TARGET_OS}-${TARGET_ARCH}"

cp \
    "$ROOT/mink-native" \
    "$ROOT/dist/releases/$ARTIFACT"

chmod 755 \
    "$ROOT/dist/releases/$ARTIFACT"

echo
echo "[5/7] Generating checksum..."

cd "$ROOT/dist/releases"

sha256sum \
    "$ARTIFACT" \
    > "$ARTIFACT.sha256"

cd "$ROOT"

echo
echo "[6/7] Building Debian package..."

if [ "$TARGET_OS" = "linux" ]; then

    "$ROOT/packaging/debian/build-deb.sh"

fi

echo
echo "[7/7] Release summary"

echo
echo "Artifacts:"
find "$ROOT/dist/releases" \
    -maxdepth 1 \
    -type f \
    -printf "  %f\n" \
    2>/dev/null || true

echo
echo "Packages:"
find "$ROOT/dist/packages" \
    -maxdepth 1 \
    -type f \
    -printf "  %f\n" \
    2>/dev/null || true

echo
echo "========================================"
echo " MINK RELEASE BUILD COMPLETE"
echo "========================================"

