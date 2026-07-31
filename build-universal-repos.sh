#!/data/data/com.termux/files/usr/bin/bash
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="${1:-0.5.0}"

echo "========================================"
echo " MINK UNIVERSAL PACKAGE SPRINT"
echo "========================================"
echo
echo "Version: $VERSION"
echo

# ----------------------------------------
# 1. Clean repository output
# ----------------------------------------

echo "[1/8] Preparing repository..."

rm -rf "$ROOT/docs/apt"
rm -rf "$ROOT/docs/termux"

mkdir -p \
    "$ROOT/docs/apt/dists/stable/main/binary-arm64" \
    "$ROOT/docs/apt/pool/main/m/mink" \
    "$ROOT/docs/termux/dists/stable/main/binary-aarch64" \
    "$ROOT/docs/termux/pool/main/m/mink"

# ----------------------------------------
# 2. Build native Mink
# ----------------------------------------

echo "[2/8] Building Mink..."

if [ ! -x "$ROOT/dist/bin/mink" ]; then
    echo "Native binary missing."
    echo "Building..."

    mkdir -p "$ROOT/dist/bin"

    c++ -std=c++17 -O2 \
        "$ROOT/native/compiler/lexer.cpp" \
        "$ROOT/native/compiler/ast.cpp" \
        "$ROOT/native/compiler/parser.cpp" \
        "$ROOT/native/compiler/bytecode.cpp" \
        "$ROOT/native/compiler/compiler.cpp" \
        "$ROOT/native/compiler/vm.cpp" \
        "$ROOT/native/mink.cpp" \
        -o "$ROOT/dist/bin/mink"
fi

chmod 755 "$ROOT/dist/bin/mink"

"$ROOT/dist/bin/mink" --version

# ----------------------------------------
# 3. Build Termux package
# ----------------------------------------

echo "[3/8] Building Termux package..."

TERMUX_PKG="$ROOT/docs/termux/pool/main/m/mink/mink_${VERSION}_aarch64.deb"
TERMUX_ROOT="$ROOT/dist/termux-package"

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
echo "Try:"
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
    "$TERMUX_PKG"

echo "Termux package created:"
echo "$TERMUX_PKG"

# ----------------------------------------
# 4. Generate Termux Packages index
# ----------------------------------------

echo "[4/8] Generating Termux APT metadata..."

TERMUX_INDEX="$ROOT/docs/termux/dists/stable/main/binary-aarch64/Packages"

SIZE=$(wc -c < "$TERMUX_PKG" | tr -d ' ')
MD5=$(md5sum "$TERMUX_PKG" | awk '{print $1}')
SHA256=$(sha256sum "$TERMUX_PKG" | awk '{print $1}')

cat > "$TERMUX_INDEX" <<PKG
Package: mink
Version: $VERSION
Architecture: aarch64
Maintainer: Mink Project
Filename: pool/main/m/mink/mink_${VERSION}_aarch64.deb
Size: $SIZE
MD5sum: $MD5
SHA256: $SHA256
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.

PKG

gzip -9 -c \
    "$TERMUX_INDEX" \
    > "$TERMUX_INDEX.gz"

cat > "$ROOT/docs/termux/dists/stable/Release" <<EOF2
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Architectures: aarch64
Components: main
Description: Mink Programming Language Repository
EOF2

# ----------------------------------------
# 5. Build Debian package
# ----------------------------------------

echo "[5/8] Preparing Debian package..."

DEB_PKG="$ROOT/repository/debian/releases/mink_${VERSION}_arm64.deb"

if [ -f "$DEB_PKG" ]; then

    cp "$DEB_PKG" \
       "$ROOT/docs/apt/pool/main/m/mink/"

else

    echo "WARNING: Debian package not found:"
    echo "$DEB_PKG"
    echo "Debian repository package will not be published."

fi

# ----------------------------------------
# 6. Generate Debian metadata
# ----------------------------------------

echo "[6/8] Generating Debian APT metadata..."

DEB_INDEX="$ROOT/docs/apt/dists/stable/main/binary-arm64/Packages"
DEB_FILE="$ROOT/docs/apt/pool/main/m/mink/mink_${VERSION}_arm64.deb"

if [ -f "$DEB_FILE" ]; then

    SIZE=$(wc -c < "$DEB_FILE" | tr -d ' ')
    MD5=$(md5sum "$DEB_FILE" | awk '{print $1}')
    SHA256=$(sha256sum "$DEB_FILE" | awk '{print $1}')

    cat > "$DEB_INDEX" <<PKG
Package: mink
Version: $VERSION
Architecture: arm64
Maintainer: Mink Project
Filename: pool/main/m/mink/mink_${VERSION}_arm64.deb
Size: $SIZE
MD5sum: $MD5
SHA256: $SHA256
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.

PKG

    gzip -9 -c \
        "$DEB_INDEX" \
        > "$DEB_INDEX.gz"

else

    echo "WARNING: No Debian package available."

fi

cat > "$ROOT/docs/apt/dists/stable/Release" <<EOF2
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Architectures: arm64
Components: main
Description: Mink Programming Language Repository
EOF2

# ----------------------------------------
# 7. Install scripts
# ----------------------------------------

echo "[7/8] Creating installation scripts..."

mkdir -p "$ROOT/docs"

cat > "$ROOT/docs/install-termux.sh" <<'INSTALL'
#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "Installing Mink repository..."

mkdir -p "$PREFIX/etc/apt/sources.list.d"

echo "deb [trusted=yes] https://gemeristhecoolest-cell.github.io/Mink/termux stable main" \
    > "$PREFIX/etc/apt/sources.list.d/mink.list"

pkg update

echo
echo "Repository added."
echo
echo "Install Mink with:"
echo
echo "  pkg install mink"
echo
INSTALL

chmod 755 "$ROOT/docs/install-termux.sh"

cat > "$ROOT/docs/install-debian.sh" <<'INSTALL'
#!/bin/sh
set -e

echo "Installing Mink repository..."

echo "deb [trusted=yes] https://gemeristhecoolest-cell.github.io/Mink/apt stable main" \
    > /etc/apt/sources.list.d/mink.list

apt-get update

echo
echo "Repository added."
echo
echo "Install Mink with:"
echo
echo "  sudo apt install mink"
echo
INSTALL

chmod 755 "$ROOT/docs/install-debian.sh"

# ----------------------------------------
# 8. GitHub Pages homepage
# ----------------------------------------

echo "[8/8] Creating GitHub Pages homepage..."

cat > "$ROOT/docs/index.html" <<'HTML'
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Mink Programming Language</title>
</head>
<body>

<h1>Mink Programming Language</h1>

<p>Universal package distribution for Mink.</p>

<h2>Termux</h2>

<pre>
curl -fsSL https://gemeristhecoolest-cell.github.io/Mink/install-termux.sh | bash
pkg install mink
</pre>

<h2>Debian / Ubuntu</h2>

<pre>
curl -fsSL https://gemeristhecoolest-cell.github.io/Mink/install-debian.sh | sudo bash
sudo apt install mink
</pre>

<h2>Project</h2>

<p>
<a href="https://github.com/gemeristhecoolest-cell/Mink">
Mink on GitHub
</a>
</p>

</body>
</html>
HTML

echo
echo "========================================"
echo " MINK UNIVERSAL PACKAGE BUILD COMPLETE"
echo "========================================"
echo
echo "Termux repository:"
echo "  docs/termux"
echo
echo "Debian repository:"
echo "  docs/apt"
echo
echo "GitHub Pages:"
echo "  docs/"
echo
echo "After publishing GitHub Pages:"
echo
echo "Termux:"
echo "  pkg install mink"
echo
echo "Debian:"
echo "  sudo apt install mink"
echo

