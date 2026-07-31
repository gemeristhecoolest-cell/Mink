#!/data/data/com.termux/files/usr/bin/bash
set -e

ROOT="$(pwd)"
VERSION="${1:-0.5.0}"

echo "========================================"
echo "      MINK PACKAGE RELEASE BUILDER"
echo "========================================"
echo
echo "Version: $VERSION"
echo

# ============================================================
# 1. CHECK NATIVE BINARY
# ============================================================

echo "[1/8] Checking Mink native binary..."

if [ ! -f "$ROOT/dist/bin/mink" ]; then
    echo "ERROR: dist/bin/mink does not exist."
    echo
    echo "Build Mink first:"
    echo "  ./build-native.sh"
    exit 1
fi

chmod 755 "$ROOT/dist/bin/mink"

echo "Native binary OK."

# ============================================================
# 2. CLEAN PACKAGE OUTPUT
# ============================================================

echo
echo "[2/8] Preparing package directories..."

rm -rf "$ROOT/dist/packages"
rm -rf "$ROOT/dist/termux-package"

mkdir -p \
    "$ROOT/dist/packages" \
    "$ROOT/dist/termux-package"

mkdir -p \
    "$ROOT/docs/apt/pool/main/m/mink" \
    "$ROOT/docs/apt/dists/stable/main/binary-arm64"

mkdir -p \
    "$ROOT/docs/termux/pool/main/m/mink" \
    "$ROOT/docs/termux/dists/stable/main/binary-aarch64"

# ============================================================
# 3. BUILD DEBIAN ARM64 PACKAGE
# ============================================================

echo
echo "[3/8] Building Debian ARM64 package..."

DEB_ROOT="$ROOT/dist/debian-package"
DEB_FILE="$ROOT/dist/packages/mink_${VERSION}_arm64.deb"

rm -rf "$DEB_ROOT"

mkdir -p \
    "$DEB_ROOT/DEBIAN" \
    "$DEB_ROOT/usr/bin" \
    "$DEB_ROOT/usr/share/mink/examples"

cp "$ROOT/dist/bin/mink" \
   "$DEB_ROOT/usr/bin/mink"

chmod 755 \
    "$DEB_ROOT/usr/bin/mink"

cp "$ROOT"/examples/*.mink \
   "$DEB_ROOT/usr/share/mink/examples/" \
   2>/dev/null || true

cat > "$DEB_ROOT/DEBIAN/control" <<CONTROL
Package: mink
Version: $VERSION
Section: devel
Priority: optional
Architecture: arm64
Maintainer: Mink Project
Description: Mink programming language
 A native programming language, compiler,
 bytecode runtime, and virtual machine.
CONTROL

cat > "$DEB_ROOT/DEBIAN/postinst" <<'POSTINST'
#!/bin/sh
set -e

echo
echo "Mink installed successfully."
echo
echo "Run:"
echo "  mink --version"
echo "  mink --help"
echo

exit 0
POSTINST

chmod 755 "$DEB_ROOT"
chmod 755 "$DEB_ROOT/DEBIAN"
chmod 644 "$DEB_ROOT/DEBIAN/control"
chmod 755 "$DEB_ROOT/DEBIAN/postinst"

dpkg-deb --build \
    "$DEB_ROOT" \
    "$DEB_FILE"

echo "Created:"
echo "$DEB_FILE"

# ============================================================
# 4. BUILD TERMUX PACKAGE
# ============================================================

echo
echo "[4/8] Building Termux ARM64 package..."

TERMUX_ROOT="$ROOT/dist/termux-package"
TERMUX_FILE="$ROOT/dist/packages/mink_${VERSION}_aarch64.deb"

rm -rf "$TERMUX_ROOT"

mkdir -p \
    "$TERMUX_ROOT/DEBIAN" \
    "$TERMUX_ROOT/data/data/com.termux/files/usr/bin" \
    "$TERMUX_ROOT/data/data/com.termux/files/usr/share/mink/examples"

cp "$ROOT/dist/bin/mink" \
   "$TERMUX_ROOT/data/data/com.termux/files/usr/bin/mink"

chmod 755 \
    "$TERMUX_ROOT/data/data/com.termux/files/usr/bin/mink"

cp "$ROOT"/examples/*.mink \
   "$TERMUX_ROOT/data/data/com.termux/files/usr/share/mink/examples/" \
   2>/dev/null || true

cat > "$TERMUX_ROOT/DEBIAN/control" <<CONTROL
Package: mink
Version: $VERSION
Section: devel
Priority: optional
Architecture: aarch64
Maintainer: Mink Project
Description: Mink programming language
 A native programming language, compiler,
 bytecode runtime, and virtual machine.
CONTROL

cat > "$TERMUX_ROOT/DEBIAN/postinst" <<'POSTINST'
#!/data/data/com.termux/files/usr/bin/sh
set -e

echo
echo "Mink installed successfully."
echo
echo "Run:"
echo "  mink --version"
echo "  mink --help"
echo

exit 0
POSTINST

chmod 755 "$TERMUX_ROOT"
chmod 755 "$TERMUX_ROOT/DEBIAN"
chmod 644 "$TERMUX_ROOT/DEBIAN/control"
chmod 755 "$TERMUX_ROOT/DEBIAN/postinst"

dpkg-deb --build \
    "$TERMUX_ROOT" \
    "$TERMUX_FILE"

echo "Created:"
echo "$TERMUX_FILE"

# ============================================================
# 5. COPY PACKAGES INTO GITHUB PAGES REPOSITORIES
# ============================================================

echo
echo "[5/8] Publishing package files..."

cp "$DEB_FILE" \
   "$ROOT/docs/apt/pool/main/m/mink/"

cp "$TERMUX_FILE" \
   "$ROOT/docs/termux/pool/main/m/mink/"

# ============================================================
# 6. CREATE APT INDEXES
# ============================================================

echo
echo "[6/8] Creating APT indexes..."

DEB_INDEX="$ROOT/docs/apt/dists/stable/main/binary-arm64/Packages"
DEB_PKG="$ROOT/docs/apt/pool/main/m/mink/mink_${VERSION}_arm64.deb"

DEB_SIZE=$(wc -c < "$DEB_PKG" | tr -d ' ')
DEB_MD5=$(md5sum "$DEB_PKG" | awk '{print $1}')
DEB_SHA256=$(sha256sum "$DEB_PKG" | awk '{print $1}')

cat > "$DEB_INDEX" <<PKG
Package: mink
Version: $VERSION
Architecture: arm64
Maintainer: Mink Project
Filename: pool/main/m/mink/mink_${VERSION}_arm64.deb
Size: $DEB_SIZE
MD5sum: $DEB_MD5
SHA256: $DEB_SHA256
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.

PKG

gzip -9 -c \
    "$DEB_INDEX" \
    > "$DEB_INDEX.gz"

TERMUX_INDEX="$ROOT/docs/termux/dists/stable/main/binary-aarch64/Packages"
TERMUX_PKG="$ROOT/docs/termux/pool/main/m/mink/mink_${VERSION}_aarch64.deb"

TERMUX_SIZE=$(wc -c < "$TERMUX_PKG" | tr -d ' ')
TERMUX_MD5=$(md5sum "$TERMUX_PKG" | awk '{print $1}')
TERMUX_SHA256=$(sha256sum "$TERMUX_PKG" | awk '{print $1}')

cat > "$TERMUX_INDEX" <<PKG
Package: mink
Version: $VERSION
Architecture: aarch64
Maintainer: Mink Project
Filename: pool/main/m/mink/mink_${VERSION}_aarch64.deb
Size: $TERMUX_SIZE
MD5sum: $TERMUX_MD5
SHA256: $TERMUX_SHA256
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.

PKG

gzip -9 -c \
    "$TERMUX_INDEX" \
    > "$TERMUX_INDEX.gz"

# ============================================================
# 7. CREATE RELEASE METADATA
# ============================================================

echo
echo "[7/8] Creating repository metadata..."

cat > "$ROOT/docs/apt/dists/stable/Release" <<EOF2
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Architectures: arm64
Components: main
Description: Mink Programming Language Repository
EOF2

cat > "$ROOT/docs/termux/dists/stable/Release" <<EOF2
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Architectures: aarch64
Components: main
Description: Mink Programming Language Repository
EOF2

# ============================================================
# 8. CREATE REPOSITORY INSTALLATION INSTRUCTIONS
# ============================================================

echo
echo "[8/8] Creating repository documentation..."

cat > "$ROOT/docs/index.html" <<HTML
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Mink Programming Language</title>
</head>
<body>

<h1>Mink Programming Language</h1>

<h2>Debian / Ubuntu</h2>

<pre>
echo "deb [trusted=yes] https://gemeristhecoolest-cell.github.io/Mink/apt stable main" | sudo tee /etc/apt/sources.list.d/mink.list
sudo apt update
sudo apt install mink
</pre>

<h2>Termux</h2>

<pre>
echo "deb [trusted=yes] https://gemeristhecoolest-cell.github.io/Mink/termux stable main" > \$PREFIX/etc/apt/sources.list.d/mink.list
pkg update
pkg install mink
</pre>

<h2>GitHub</h2>

<a href="https://github.com/gemeristhecoolest-cell/Mink">
Mink Repository
</a>

</body>
</html>
HTML

echo
echo "========================================"
echo " MINK PACKAGE BUILD COMPLETE"
echo "========================================"
echo
echo "Debian package:"
echo "$DEB_FILE"
echo
echo "Termux package:"
echo "$TERMUX_FILE"
echo
echo "GitHub Pages directories:"
echo "  docs/apt"
echo "  docs/termux"
echo
echo "Next:"
echo
echo "  git add ."
echo "  git commit -m \"Publish Mink $VERSION packages\""
echo "  git push origin main"
echo
echo "After GitHub Pages updates:"
echo
echo "Debian:"
echo "  sudo apt install mink"
echo
echo "Termux:"
echo "  pkg install mink"
echo

