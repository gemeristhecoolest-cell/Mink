#!/bin/sh

set -e

MINK_HOME="${MINK_HOME:-$HOME/.mink}"

echo
echo "================================"
echo "        MINK INSTALLER"
echo "================================"
echo

echo "[1/7] Detecting operating system..."

OS="unknown"

if [ -n "$TERMUX_VERSION" ]; then
    OS="termux"
elif [ "$(uname -s)" = "Linux" ]; then
    OS="linux"
elif [ "$(uname -s)" = "Darwin" ]; then
    OS="macos"
elif [ "$(uname -s)" = "MINGW"* ]; then
    OS="windows"
fi

echo "Detected: $OS"

echo
echo "[2/7] Creating Mink directories..."

mkdir -p \
    "$MINK_HOME/bin" \
    "$MINK_HOME/models" \
    "$MINK_HOME/cache" \
    "$MINK_HOME/logs" \
    "$MINK_HOME/config"

echo
echo "[3/7] Installing Mink configuration..."

cat > "$MINK_HOME/config/mink.conf" <<EOF
MINK_HOME=$MINK_HOME
MINK_OS=$OS
AI_ENABLED=true
AI_AUTOSTART=true
AI_HOST=127.0.0.1
AI_PORT=8080
EOF

echo
echo "[4/7] Detecting hardware..."

uname -a > "$MINK_HOME/config/system.info"

if command -v uname >/dev/null 2>&1; then
    uname -m > "$MINK_HOME/config/architecture"
fi

if command -v nproc >/dev/null 2>&1; then
    nproc > "$MINK_HOME/config/cpu-cores"
fi

if command -v free >/dev/null 2>&1; then
    free -h > "$MINK_HOME/config/memory"
fi

echo
echo "[5/7] Installing Mink components..."

if [ -d "$(dirname "$0")/../bin" ]; then

    cp -r "$(dirname "$0")/../bin/"* \
        "$MINK_HOME/bin/" \
        2>/dev/null || true

fi

chmod +x "$MINK_HOME/bin/"* 2>/dev/null || true

echo
echo "[6/7] Configuring automatic startup..."

if [ "$OS" = "termux" ]; then

    echo "Configuring Termux startup."

    mkdir -p "$HOME/.termux/boot"

    if [ -f "$MINK_HOME/bin/mink-boot" ]; then

        cp "$MINK_HOME/bin/mink-boot" \
            "$HOME/.termux/boot/mink"

    fi

    chmod +x "$HOME/.termux/boot/mink" \
        2>/dev/null || true

    echo "Termux boot integration configured."

elif [ "$OS" = "linux" ]; then

    echo "Linux detected."

    if command -v systemctl >/dev/null 2>&1; then

        echo "systemd detected."

        echo "System service configuration will be installed."

    else

        echo "systemd not available."

    fi

fi

echo
echo "[7/7] Finalizing installation..."

touch "$MINK_HOME/config/initialized"

echo
echo "Mink installation complete."
echo

echo "Mink Home:"
echo "$MINK_HOME"

echo
echo "Starting Mink..."

if [ -x "$MINK_HOME/bin/mink-init" ]; then

    "$MINK_HOME/bin/mink-init" \
        >> "$MINK_HOME/logs/install.log" \
        2>&1

fi

echo
echo "================================"
echo "          MINK READY"
echo "================================"
echo

