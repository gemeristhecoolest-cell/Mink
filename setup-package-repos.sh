#!/bin/sh
set -eu

VERSION="${1:-0.5.0}"
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
DOCS="$ROOT/docs"
DEBIAN_REPO="$DOCS/debian"
POOL="$DEBIAN_REPO/pool/main/m/mink"
DIST="$DEBIAN_REPO/dists/stable"
INDEX="$DIST/main/binary-arm64"

echo "========================================"
echo "      MINK PACKAGE REPOSITORY SETUP"
echo "========================================"
echo
echo "Version: $VERSION"
echo

echo "[1/8] Building native Mink..."

if [ ! -x "$ROOT/build-native.sh" ]; then
    echo "ERROR: build-native.sh not found."
    exit 1
fi

"$ROOT/build-native.sh"

echo
echo "[2/8] Detecting architecture..."

ARCH_RAW="$(uname -m)"

case "$ARCH_RAW" in
    aarch64|arm64)
        DEB_ARCH="arm64"
        ;;
    x86_64|amd64)
        DEB_ARCH="amd64"
        ;;
    armv7l|armv6l|arm)
        DEB_ARCH="armhf"
        ;;
    i686|i386)
        DEB_ARCH="i386"
        ;;
    *)
        echo "ERROR: Unsupported architecture: $ARCH_RAW"
        exit 1
        ;;
esac

echo "Detected: $ARCH_RAW"
echo "Package architecture: $DEB_ARCH"

INDEX="$DIST/main/binary-$DEB_ARCH"
PACKAGE_NAME="mink_${VERSION}_${DEB_ARCH}.deb"
DEB_FILE="$POOL/$PACKAGE_NAME"

echo
echo "[3/8] Creating Debian package..."

PKG_ROOT="$ROOT/dist/package-repo-deb"

rm -rf "$PKG_ROOT"

mkdir -p \
    "$PKG_ROOT/DEBIAN" \
    "$PKG_ROOT/usr/bin" \
    "$PKG_ROOT/usr/share/mink/examples"

chmod 755 "$PKG_ROOT"
chmod 755 "$PKG_ROOT/DEBIAN"
chmod 755 "$PKG_ROOT/usr"
chmod 755 "$PKG_ROOT/usr/bin"
chmod 755 "$PKG_ROOT/usr/share"
chmod 755 "$PKG_ROOT/usr/share/mink"
chmod 755 "$PKG_ROOT/usr/share/mink/examples"

if [ ! -f "$ROOT/dist/bin/mink" ]; then
    echo "ERROR: dist/bin/mink not found."
    exit 1
fi

cp "$ROOT/dist/bin/mink" "$PKG_ROOT/usr/bin/mink"
chmod 755 "$PKG_ROOT/usr/bin/mink"

if [ -d "$ROOT/examples" ]; then
    cp "$ROOT"/examples/*.mink \
        "$PKG_ROOT/usr/share/mink/examples/" \
        2>/dev/null || true
fi

cat > "$PKG_ROOT/DEBIAN/control" <<CONTROL
Package: mink
Version: $VERSION
Section: devel
Priority: optional
Architecture: $DEB_ARCH
Maintainer: Mink Project
Description: Mink programming language
 Mink is a native programming language with a compiler,
 bytecode runtime, and virtual machine.
CONTROL

cat > "$PKG_ROOT/DEBIAN/postinst" <<'POSTINST'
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
POSTINST

chmod 644 "$PKG_ROOT/DEBIAN/control"
chmod 755 "$PKG_ROOT/DEBIAN/postinst"

echo
echo "[4/8] Building .deb..."

mkdir -p "$POOL"

rm -f "$DEB_FILE"

dpkg-deb --build "$PKG_ROOT" "$DEB_FILE"

echo "Created:"
echo "$DEB_FILE"

echo
echo "[5/8] Generating APT Packages index..."

mkdir -p "$INDEX"

DEB_SIZE="$(wc -c < "$DEB_FILE" | tr -d ' ')"
DEB_MD5="$(md5sum "$DEB_FILE" | cut -d ' ' -f 1)"
DEB_SHA256="$(sha256sum "$DEB_FILE" | cut -d ' ' -f 1)"

cat > "$INDEX/Packages" <<PACKAGE_INDEX
Package: mink
Version: $VERSION
Section: devel
Priority: optional
Architecture: $DEB_ARCH
Maintainer: Mink Project
Filename: pool/main/m/mink/$PACKAGE_NAME
Size: $DEB_SIZE
MD5sum: $DEB_MD5
SHA256: $DEB_SHA256
Description: Mink programming language
 Mink is a native programming language with a compiler,
 bytecode runtime, and virtual machine.

PACKAGE_INDEX

gzip -9 -c "$INDEX/Packages" > "$INDEX/Packages.gz"

echo
echo "[6/8] Generating APT Release metadata..."

mkdir -p "$DIST"

PACKAGES_SIZE="$(wc -c < "$INDEX/Packages" | tr -d ' ')"
PACKAGES_MD5="$(md5sum "$INDEX/Packages" | cut -d ' ' -f 1)"
PACKAGES_SHA256="$(sha256sum "$INDEX/Packages" | cut -d ' ' -f 1)"

PACKAGES_GZ_SIZE="$(wc -c < "$INDEX/Packages.gz" | tr -d ' ')"
PACKAGES_GZ_MD5="$(md5sum "$INDEX/Packages.gz" | cut -d ' ' -f 1)"
PACKAGES_GZ_SHA256="$(sha256sum "$INDEX/Packages.gz" | cut -d ' ' -f 1)"

cat > "$DIST/Release" <<RELEASE
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Version: $VERSION
Architectures: $DEB_ARCH
Components: main
Description: Mink Programming Language Repository

MD5Sum:
 $PACKAGES_MD5 $PACKAGES_SIZE main/binary-$DEB_ARCH/Packages
 $PACKAGES_GZ_MD5 $PACKAGES_GZ_SIZE main/binary-$DEB_ARCH/Packages.gz

SHA256:
 $PACKAGES_SHA256 $PACKAGES_SIZE main/binary-$DEB_ARCH/Packages
 $PACKAGES_GZ_SHA256 $PACKAGES_GZ_SIZE main/binary-$DEB_ARCH/Packages.gz
RELEASE

echo
echo "[7/8] Generating repository manifest..."

mkdir -p "$DEBIAN_REPO/metadata"

sha256sum \
    "$DEB_FILE" \
    "$INDEX/Packages" \
    "$INDEX/Packages.gz" \
    "$DIST/Release" \
    > "$DEBIAN_REPO/metadata/SHA256SUMS"

cat > "$DEBIAN_REPO/README.md" <<README
# Mink APT Repository

Mink version: $VERSION

Architecture: $DEB_ARCH

Package:

$PACKAGE_NAME

Repository structure generated successfully.

Install:

    sudo apt update
    sudo apt install mink
README

echo
echo "[8/8] Verifying repository..."

test -f "$DEB_FILE"
test -f "$INDEX/Packages"
test -f "$INDEX/Packages.gz"
test -f "$DIST/Release"

echo
echo "========================================"
echo " MINK PACKAGE REPOSITORY READY"
echo "========================================"
echo
echo "Package:"
echo "$DEB_FILE"
echo
echo "APT index:"
echo "$INDEX/Packages"
echo
echo "Release:"
echo "$DIST/Release"
echo
echo "Architecture:"
echo "$DEB_ARCH"
echo
echo "Next:"
echo "git add docs setup-package-repos.sh"
echo "git commit -m \"Publish Mink $VERSION APT repository\""
echo "git push origin main"
echo
