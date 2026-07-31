#!/bin/sh
set -e

VERSION="${MINK_VERSION:-0.5.0}"
REPO="${MINK_REPO:-YOUR_GITHUB_USERNAME/YOUR_MINK_REPO}"
BASE_URL="https://github.com/${REPO}/releases/download/v${VERSION}"

echo "========================================"
echo "        MINK UNIVERSAL INSTALLER"
echo "========================================"
echo
echo "Version: $VERSION"
echo

OS="$(uname -s 2>/dev/null || echo unknown)"
ARCH="$(uname -m 2>/dev/null || echo unknown)"

if [ -n "${TERMUX_VERSION:-}" ]; then
    PLATFORM="termux"
else
    PLATFORM="linux"
fi

case "$ARCH" in
    aarch64|arm64)
        MINK_ARCH="arm64"
        ;;
    x86_64|amd64)
        MINK_ARCH="amd64"
        ;;
    armv7l|armv7|armhf|arm)
        MINK_ARCH="armhf"
        ;;
    i686|i386)
        MINK_ARCH="i386"
        ;;
    *)
        echo "ERROR: Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

echo "Platform:    $PLATFORM"
echo "Architecture: $MINK_ARCH"
echo

if [ "$PLATFORM" = "termux" ]; then

    echo "[1/4] Installing Mink for Termux..."

    PREFIX="${PREFIX:-$HOME/.local}"

    mkdir -p "$PREFIX/bin"

    BINARY_URL="$BASE_URL/mink-${VERSION}-${MINK_ARCH}-termux"

    echo "Downloading:"
    echo "$BINARY_URL"
    echo

    if command -v curl >/dev/null 2>&1; then
        curl -fL "$BINARY_URL" -o "$PREFIX/bin/mink"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$PREFIX/bin/mink" "$BINARY_URL"
    else
        echo "ERROR: curl or wget is required."
        exit 1
    fi

    chmod 755 "$PREFIX/bin/mink"

    case ":${PATH}:" in
        *":$PREFIX/bin:"*)
            ;;
        *)
            echo
            echo "Add this to your shell profile:"
            echo
            echo "export PATH=\"$PREFIX/bin:\$PATH\""
            ;;
    esac

else

    echo "[1/4] Installing Mink for Linux..."

    if command -v apt-get >/dev/null 2>&1; then

        echo "[2/4] Debian-based Linux detected."

        TMP_DIR="$(mktemp -d)"
        trap 'rm -rf "$TMP_DIR"' EXIT

        DEB_URL="$BASE_URL/mink_${VERSION}_${MINK_ARCH}.deb"

        echo "Downloading:"
        echo "$DEB_URL"
        echo

        if command -v curl >/dev/null 2>&1; then
            curl -fL "$DEB_URL" -o "$TMP_DIR/mink.deb"
        elif command -v wget >/dev/null 2>&1; then
            wget -O "$TMP_DIR/mink.deb" "$DEB_URL"
        else
            echo "ERROR: curl or wget is required."
            exit 1
        fi

        echo
        echo "[3/4] Installing Debian package..."

        if [ "$(id -u)" -eq 0 ]; then
            dpkg -i "$TMP_DIR/mink.deb"
        elif command -v sudo >/dev/null 2>&1; then
            sudo dpkg -i "$TMP_DIR/mink.deb"
        else
            echo "ERROR: Root privileges or sudo are required."
            exit 1
        fi

    else

        echo "[2/4] Generic Linux detected."

        INSTALL_DIR="${MINK_INSTALL_DIR:-$HOME/.local/bin}"

        mkdir -p "$INSTALL_DIR"

        BINARY_URL="$BASE_URL/mink-${VERSION}-${MINK_ARCH}-linux"

        echo "Downloading:"
        echo "$BINARY_URL"
        echo

        if command -v curl >/dev/null 2>&1; then
            curl -fL "$BINARY_URL" -o "$INSTALL_DIR/mink"
        elif command -v wget >/dev/null 2>&1; then
            wget -O "$INSTALL_DIR/mink" "$BINARY_URL"
        else
            echo "ERROR: curl or wget is required."
            exit 1
        fi

        chmod 755 "$INSTALL_DIR/mink"

        echo
        echo "Mink installed to:"
        echo "$INSTALL_DIR/mink"

        case ":${PATH}:" in
            *":$INSTALL_DIR:"*)
                ;;
            *)
                echo
                echo "Add this to your shell profile:"
                echo
                echo "export PATH=\"$INSTALL_DIR:\$PATH\""
                ;;
        esac

    fi

fi

echo
echo "[4/4] Verifying installation..."

if command -v mink >/dev/null 2>&1; then
    echo
    mink --version
    echo
    echo "========================================"
    echo " MINK INSTALLATION SUCCESSFUL"
    echo "========================================"
else
    echo
    echo "Mink was installed, but it is not currently in PATH."
    echo "Restart your terminal or update PATH as shown above."
fi
