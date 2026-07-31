#!/bin/sh

set -e

PREFIX="${PREFIX:-/usr/local}"

echo "Installing Mink..."

mkdir -p "$PREFIX/bin"
mkdir -p "$PREFIX/lib/mink"

if [ ! -f "dist/bin/mink" ]; then
    echo "Mink error: native binary not found."
    echo "Build Mink first."
    exit 1
fi

cp dist/bin/mink \
   "$PREFIX/bin/mink"

chmod +x \
   "$PREFIX/bin/mink"

echo ""
echo "Mink installed successfully."
echo ""
echo "Run:"
echo ""
echo "    mink"
echo ""
