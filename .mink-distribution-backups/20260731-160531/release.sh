#!/data/data/com.termux/files/usr/bin/bash

set -e

VERSION="${1:-0.1.0}"

ROOT="$(cd "$(dirname "$0")" && pwd)"
DIST="$ROOT/dist"
REPO="$ROOT/repository/debian"

ARCH_RAW="$(dpkg --print-architecture 2>/dev/null || echo unknown)"

case "$ARCH_RAW" in
    aarch64)
        ARCH="arm64"
        ;;
    x86_64|amd64)
        ARCH="amd64"
        ;;
    arm|armhf)
        ARCH="armhf"
        ;;
    *)
        ARCH="$ARCH_RAW"
        ;;
esac

PACKAGE_NAME="mink_${VERSION}_${ARCH}.deb"

echo ""
echo "========================================"
echo "       MINK RELEASE BUILDER"
echo "========================================"

echo ""
echo "Version:      $VERSION"
echo "Architecture: $ARCH"

echo ""
echo "[1/10] Checking source..."

if [ ! -f "$ROOT/native/mink.cpp" ]; then
    echo "ERROR: native/mink.cpp not found."
    exit 1
fi

echo "Source OK."

echo ""
echo "[2/10] Building native Mink..."

mkdir -p "$DIST/bin"

g++ -std=c++17 -O2 \
    "$ROOT/native/compiler/lexer.cpp" \
    "$ROOT/native/compiler/ast.cpp" \
    "$ROOT/native/compiler/parser.cpp" \
    "$ROOT/native/compiler/bytecode.cpp" \
    "$ROOT/native/compiler/compiler.cpp" \
    "$ROOT/native/compiler/vm.cpp" \
    "$ROOT/native/mink.cpp" \
    -o "$DIST/bin/mink"

chmod 755 "$DIST/bin/mink"

echo "Native build complete."

echo ""
echo "[3/10] Running Mink CLI test..."

"$DIST/bin/mink" --version

"$DIST/bin/mink" --help

echo ""
echo "CLI test passed."

echo ""
echo "[4/10] Creating package tree..."

PKG="$DIST/release-deb"

rm -rf "$PKG"

mkdir -p \
    "$PKG/DEBIAN" \
    "$PKG/usr/bin" \
    "$PKG/usr/share/mink/examples"

chmod 755 \
    "$PKG" \
    "$PKG/DEBIAN" \
    "$PKG/usr" \
    "$PKG/usr/bin" \
    "$PKG/usr/share" \
    "$PKG/usr/share/mink" \
    "$PKG/usr/share/mink/examples"

echo ""
echo "[5/10] Installing Mink into package..."

cp \
    "$DIST/bin/mink" \
    "$PKG/usr/bin/mink"

chmod 755 \
    "$PKG/usr/bin/mink"

cp "$ROOT"/examples/*.mink \
    "$PKG/usr/share/mink/examples/" \
    2>/dev/null || true

find \
    "$PKG/usr/share/mink/examples" \
    -type f \
    -exec chmod 644 {} \;

echo ""
echo "[6/10] Creating package metadata..."

cat > "$PKG/DEBIAN/control" <<EOF
Package: mink
Version: $VERSION
Section: devel
Priority: optional
Architecture: $ARCH
Maintainer: Mink Project
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.
EOF

cat > "$PKG/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e

echo ""
echo "Mink installed successfully."
echo "Run: mink --help"
echo ""

exit 0
EOF

chmod 644 "$PKG/DEBIAN/control"
chmod 755 "$PKG/DEBIAN/postinst"

echo ""
echo "[7/10] Building Debian package..."

mkdir -p \
    "$REPO/pool/main/m/mink" \
    "$REPO/dists/stable/main/binary-$ARCH" \
    "$REPO/releases"

rm -f \
    "$REPO/releases"/mink_*.deb

dpkg-deb \
    --build \
    "$PKG" \
    "$REPO/releases/$PACKAGE_NAME"

cp \
    "$REPO/releases/$PACKAGE_NAME" \
    "$REPO/pool/main/m/mink/$PACKAGE_NAME"

echo ""
echo "[8/10] Generating Packages index..."

INDEX="$REPO/dists/stable/main/binary-$ARCH"

rm -f \
    "$INDEX/Packages" \
    "$INDEX/Packages.gz"

PACKAGE="$REPO/pool/main/m/mink/$PACKAGE_NAME"

SIZE=$(wc -c < "$PACKAGE" | tr -d ' ')
MD5=$(md5sum "$PACKAGE" | awk '{print $1}')
SHA256=$(sha256sum "$PACKAGE" | awk '{print $1}')

cat > "$INDEX/Packages" <<EOF
Package: mink
Version: $VERSION
Architecture: $ARCH
Maintainer: Mink Project
Filename: pool/main/m/mink/$PACKAGE_NAME
Size: $SIZE
MD5sum: $MD5
SHA256: $SHA256
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.

EOF

gzip -9 -c \
    "$INDEX/Packages" \
    > "$INDEX/Packages.gz"

echo ""
echo "[9/10] Generating Release metadata..."

DIST_DIR="$REPO/dists/stable"

PACKAGES_SIZE=$(wc -c < "$INDEX/Packages" | tr -d ' ')
PACKAGES_MD5=$(md5sum "$INDEX/Packages" | awk '{print $1}')
PACKAGES_SHA256=$(sha256sum "$INDEX/Packages" | awk '{print $1}')

PACKAGES_GZ_SIZE=$(wc -c < "$INDEX/Packages.gz" | tr -d ' ')
PACKAGES_GZ_MD5=$(md5sum "$INDEX/Packages.gz" | awk '{print $1}')
PACKAGES_GZ_SHA256=$(sha256sum "$INDEX/Packages.gz" | awk '{print $1}')

cat > "$DIST_DIR/Release" <<EOF
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Version: $VERSION
Architectures: $ARCH
Components: main
Description: Mink Programming Language Repository

MD5Sum:
 $PACKAGES_MD5 $PACKAGES_SIZE main/binary-$ARCH/Packages
 $PACKAGES_GZ_MD5 $PACKAGES_GZ_SIZE main/binary-$ARCH/Packages.gz

SHA256:
 $PACKAGES_SHA256 $PACKAGES_SIZE main/binary-$ARCH/Packages
 $PACKAGES_GZ_SHA256 $PACKAGES_GZ_SIZE main/binary-$ARCH/Packages.gz
EOF

echo ""
echo "[10/10] Creating release manifest..."

mkdir -p "$REPO/metadata"

sha256sum \
    "$DIST_DIR/Release" \
    "$INDEX/Packages" \
    "$INDEX/Packages.gz" \
    "$REPO/releases/$PACKAGE_NAME" \
    > "$REPO/metadata/SHA256SUMS"

cat > "$REPO/releases/manifest.txt" <<EOF
Mink Release
============

Version: $VERSION
Architecture: $ARCH

Package:
$PACKAGE_NAME

Status:
Build successful.
APT metadata generated.
Repository ready for signing.
EOF

echo ""
echo "========================================"
echo " MINK RELEASE BUILD SUCCESSFUL"
echo "========================================"

echo ""
echo "Version:"
echo "$VERSION"

echo ""
echo "Architecture:"
echo "$ARCH"

echo ""
echo "Package:"
echo "$REPO/releases/$PACKAGE_NAME"

echo ""
echo "APT Repository:"
echo "$REPO"

echo ""
echo "Next step:"
echo "Sign Release metadata and publish repository."

