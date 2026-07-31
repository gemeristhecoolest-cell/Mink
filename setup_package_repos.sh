#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="${1:-0.5.0}"

echo "========================================"
echo "       MINK PACKAGE REPOSITORY SPRINT"
echo "========================================"
echo
echo "Version: $VERSION"
echo "Repository: gemeristhecoolest-cell/Mink"
echo

mkdir -p "$ROOT/docs/apt/dists/stable/main/binary-arm64"
mkdir -p "$ROOT/docs/apt/pool/main/m/mink"
mkdir -p "$ROOT/docs/termux/dists/stable/main/binary-aarch64"
mkdir -p "$ROOT/docs/termux/pool/main/m/mink"
mkdir -p "$ROOT/installer"

echo "[1/6] Creating Debian repository installer..."

cat > "$ROOT/installer/setup-debian-repo.sh" <<'INSTALL'
#!/bin/sh
set -e

REPO_URL="https://gemeristhecoolest-cell.github.io/Mink/apt"
LIST="/etc/apt/sources.list.d/mink.list"

echo "Adding Mink APT repository..."

echo "deb [trusted=yes] $REPO_URL stable main" > "$LIST"

apt-get update

echo
echo "Mink repository configured."
echo "Install Mink with:"
echo
echo "    sudo apt install mink"
echo
INSTALL

chmod +x "$ROOT/installer/setup-debian-repo.sh"

echo "[2/6] Creating Termux repository installer..."

cat > "$ROOT/installer/setup-termux-repo.sh" <<'INSTALL'
#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO_URL="https://gemeristhecoolest-cell.github.io/Mink/termux"
LIST="$PREFIX/etc/apt/sources.list.d/mink.list"

mkdir -p "$PREFIX/etc/apt/sources.list.d"

echo "Adding Mink Termux repository..."

echo "deb [trusted=yes] $REPO_URL stable main" > "$LIST"

pkg update

echo
echo "Mink repository configured."
echo "Install Mink with:"
echo
echo "    pkg install mink"
echo
INSTALL

chmod +x "$ROOT/installer/setup-termux-repo.sh"

echo "[3/6] Creating Debian package repository..."

DEB="mink_${VERSION}_arm64.deb"

if [ -f "$ROOT/repository/debian/releases/$DEB" ]; then
    cp "$ROOT/repository/debian/releases/$DEB" \
       "$ROOT/docs/apt/pool/main/m/mink/"
else
    echo "WARNING: $DEB not found."
    echo "Build it first with:"
    echo
    echo "    ./release.sh $VERSION"
fi

echo "[4/6] Creating Debian Packages index..."

DEB_PATH="$ROOT/docs/apt/pool/main/m/mink/$DEB"
INDEX="$ROOT/docs/apt/dists/stable/main/binary-arm64/Packages"

if [ -f "$DEB_PATH" ]; then
    SIZE=$(wc -c < "$DEB_PATH" | tr -d ' ')
    MD5=$(md5sum "$DEB_PATH" | awk '{print $1}')
    SHA256=$(sha256sum "$DEB_PATH" | awk '{print $1}')

    cat > "$INDEX" <<PKG
Package: mink
Version: $VERSION
Architecture: arm64
Maintainer: Mink Project
Filename: pool/main/m/mink/$DEB
Size: $SIZE
MD5sum: $MD5
SHA256: $SHA256
Description: Mink programming language
 A native programming language, compiler, bytecode runtime,
 and virtual machine.
PKG

    gzip -9 -c "$INDEX" > "$INDEX.gz"
fi

echo "[5/6] Creating repository metadata..."

cat > "$ROOT/docs/apt/dists/stable/Release" <<EOF2
Origin: Mink Project
Label: Mink
Suite: stable
Codename: stable
Architectures: arm64
Components: main
Description: Mink Programming Language Repository
EOF2

echo "[6/6] Creating repository README..."

cat > "$ROOT/docs/README.md" <<EOF2
# Mink Package Repository

## Debian / Ubuntu

Configure the repository:

    sudo sh installer/setup-debian-repo.sh

Then install:

    sudo apt install mink

## Termux

Configure the repository:

    bash installer/setup-termux-repo.sh

Then install:

    pkg install mink

## Project

https://github.com/gemeristhecoolest-cell/Mink
EOF2

echo
echo "========================================"
echo " PACKAGE REPOSITORY SETUP COMPLETE"
echo "========================================"
echo
echo "Next:"
echo
echo "1. Push the repository to GitHub."
echo "2. Enable GitHub Pages."
echo "3. Set GitHub Pages source to the /docs folder."
echo
echo "Debian:"
echo "  sudo apt install mink"
echo
echo "Termux:"
echo "  pkg install mink"
echo
