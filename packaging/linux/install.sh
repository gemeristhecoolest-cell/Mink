#!/bin/sh

set -eu

PREFIX="${PREFIX:-/usr/local}"

ROOT="$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)"

VERSION="$(cat "$ROOT/VERSION")"

echo "========================================"
echo "        MINK LINUX INSTALLER"
echo "========================================"
echo
echo "Version: $VERSION"
echo "Prefix:  $PREFIX"
echo

if [ ! -f "$ROOT/dist/bin/mink" ]; then
    echo "Mink native binary not found."
    echo
    echo "Build it first:"
    echo
    echo "  ./build-native.sh"
    exit 1
fi

mkdir -p "$PREFIX/bin"

cp "$ROOT/dist/bin/mink" \
   "$PREFIX/bin/mink"

chmod 755 \
   "$PREFIX/bin/mink"

echo
echo "Mink installed."
echo
echo "Run:"
echo
echo "  mink --version"
echo "  mink --help"
echo

