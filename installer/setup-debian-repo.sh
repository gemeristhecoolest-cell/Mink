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
