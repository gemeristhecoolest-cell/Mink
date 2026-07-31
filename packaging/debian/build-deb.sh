#!/bin/sh

set -e

ROOT="$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)"

VERSION="${1:-0.5.0}"

ARCH_RAW="$(dpkg --print-architecture 2>/dev/null || uname -m)"

case "$ARCH_RAW" in
    arm64|aarch64)
        ARCH="arm64"
        ;;
    amd64|x86_64)
        ARCH="amd64"
        ;;
    armhf|armv7l|arm)
        ARCH="armhf"
        ;;
    i386|i686)
        ARCH="i386"
        ;;
    *)
        echo "Unsupported Debian architecture: $ARCH_RAW"
        exit 1
        ;;
esac

PKG_ROOT="$ROOT/dist/release-deb"
PACKAGE_DIR="$ROOT/dist/packages"
PACKAGE_NAME="mink_${VERSION}_${ARCH}.deb"
PACKAGE="$PACKAGE_DIR/$PACKAGE_NAME"

echo
echo "========================================"
echo "        MINK DEBIAN PACKAGE"
echo "========================================"
echo
echo "Version: $VERSION"
echo "Arch:    $ARCH"
echo

echo "[1/6] Cleaning old package tree..."

rm -rf "$PKG_ROOT"

echo "[2/6] Creating package tree..."

mkdir -p \
    "$PKG_ROOT/DEBIAN" \
    "$PKG_ROOT/usr/bin" \
    "$PKG_ROOT/usr/share/mink/examples" \
    "$PACKAGE_DIR"

# Debian package directories must have valid permissions.
chmod 755 "$PKG_ROOT"
chmod 755 "$PKG_ROOT/DEBIAN"
chmod 755 "$PKG_ROOT/usr"
chmod 755 "$PKG_ROOT/usr/bin"
chmod 755 "$PKG_ROOT/usr/share"
chmod 755 "$PKG_ROOT/usr/share/mink"
chmod 755 "$PKG_ROOT/usr/share/mink/examples"

echo "[3/6] Installing native Mink binary..."

if [ ! -f "$ROOT/dist/bin/mink" ]; then
    echo
    echo "ERROR: Native Mink binary not found:"
    echo "  $ROOT/dist/bin/mink"
    echo
    echo "Build Mink first."
    exit 1
fi

cp \
    "$ROOT/dist/bin/mink" \
    "$PKG_ROOT/usr/bin/mink"

chmod 755 \
    "$PKG_ROOT/usr/bin/mink"

if [ -d "$ROOT/examples" ]; then
    cp "$ROOT"/examples/*.mink \
        "$PKG_ROOT/usr/share/mink/examples/" \
        2>/dev/null || true
fi

echo "[4/6] Creating Debian metadata..."

cat > "$PKG_ROOT/DEBIAN/control" <<EOF2
Package: mink
Version: $VERSION
Section: devel
Priority: optional
Architecture: $ARCH
Maintainer: Mink Project
Description: Mink programming language
 A native programming language with compiler,
 bytecode runtime, and virtual machine.
EOF2

cat > "$PKG_ROOT/DEBIAN/postinst" <<'EOF2'
#!/bin/sh
set -e

echo
echo "Mink installed successfully."
echo
echo "Try:"
echo "  mink --version"
echo "  mink --help"
echo

exit 0
EOF2

chmod 644 "$PKG_ROOT/DEBIAN/control"
chmod 755 "$PKG_ROOT/DEBIAN/postinst"

echo "[5/6] Validating package tree permissions..."

# Final permission enforcement immediately before dpkg-deb.
chmod 755 "$PKG_ROOT"
chmod 755 "$PKG_ROOT/DEBIAN"
chmod 644 "$PKG_ROOT/DEBIAN/control"
chmod 755 "$PKG_ROOT/DEBIAN/postinst"

echo
echo "Package tree:"
echo "  $PKG_ROOT"
echo

echo "DEBIAN permissions:"
ls -ld "$PKG_ROOT/DEBIAN"

echo
echo "Control file:"
ls -l "$PKG_ROOT/DEBIAN/control"

echo
echo "Post-install script:"
ls -l "$PKG_ROOT/DEBIAN/postinst"

echo
echo "[6/6] Building Debian package..."

rm -f "$PACKAGE"

dpkg-deb \
    --build \
    "$PKG_ROOT" \
    "$PACKAGE"

echo
echo "========================================"
echo " MINK DEBIAN PACKAGE BUILD SUCCESSFUL"
echo "========================================"
echo
echo "Package:"
echo "  $PACKAGE"
echo

if command -v dpkg-deb >/dev/null 2>&1; then
    echo "Package information:"
    dpkg-deb --info "$PACKAGE" | sed -n '1,12p'
fi

echo
