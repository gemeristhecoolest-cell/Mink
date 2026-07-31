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
