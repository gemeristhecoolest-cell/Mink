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
