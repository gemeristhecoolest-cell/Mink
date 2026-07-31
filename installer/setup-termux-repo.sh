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
