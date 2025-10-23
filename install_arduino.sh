#!/usr/bin/env bash
set -euo pipefail

# install_arduino_kali.sh
# Installs Arduino IDE on Debian-based distributions (Kali Linux compatible).
# Tries APT first, falls back to downloading the latest Linux package from Arduino's official releases.
# Adds udev rules for USB access and creates a desktop entry.

INSTALL_DIR_DEFAULT="$HOME/.local/arduino"
INSTALL_DIR="$INSTALL_DIR_DEFAULT"
DESKTOP_FILE_DIR="$HOME/.local/share/applications"

show_help(){
  cat <<EOF
Usage: $0 [--install-dir DIR]

This script installs the Arduino IDE on Debian-based systems (Kali). It will:
 - attempt to install via apt (arduino package or snap if available),
 - fallback to downloading the official Arduino Linux bundle and extracting it,
 - create udev rules for USB device access (requires sudo),
 - create a desktop entry so it appears in the applications menu.

Options:
  --install-dir DIR   where to extract the Arduino bundle (default: $INSTALL_DIR_DEFAULT)
  -h, --help          show this help
EOF
}

while [[ ${#} -gt 0 ]]; do
  case "$1" in
    --install-dir)
      INSTALL_DIR="$2"; shift 2;;
    -h|--help)
      show_help; exit 0;;
    *)
      echo "Unknown arg: $1"; show_help; exit 1;;
  esac
done

require_cmd(){
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 2
  fi
}

echo "Installing Arduino IDE (Kali) -- install dir: $INSTALL_DIR"

# Try apt first
if command -v apt >/dev/null 2>&1; then
  echo "Attempting apt install (may provide distro package)..."
  sudo apt update
  if sudo apt install -y arduino || sudo apt install -y arduino-core; then
    echo "Installed Arduino via apt. Creating desktop entry and udev rules..."
    APT_INSTALLED=true
  else
    echo "apt package not available or failed. Will download official bundle."
    APT_INSTALLED=false
  fi
else
  APT_INSTALLED=false
fi

if [[ "$APT_INSTALLED" != true ]]; then
  # Try to download latest release from arduino.cc
  require_cmd curl
  require_cmd tar
  mkdir -p "$INSTALL_DIR"

  echo "Fetching Arduino latest release URL from arduino.cc..."
  # Arduino provides a downloads page; we try to find a linux 64-bit bundle link
  downloads_html=$(curl -fsSL https://www.arduino.cc/en/software)
  download_link=$(printf '%s' "$downloads_html" | grep -oP 'https?://downloads.arduino.cc/arduino-[0-9.]+-linux64.tar.xz' | head -n1 || true)

  if [[ -z "$download_link" ]]; then
    echo "Could not find download link on arduino.cc; trying GitHub releases (arduino/arduino-cli or arduino/arduino-desktop)..."
    # Fallback: use GitHub releases for 'arduino/arduino' or 'arduino/arduino-desktop'
    # Attempt arduino/arduino-desktop latest linux x86_64 asset
    gh_api="https://api.github.com/repos/arduino/arduino-desktop/releases/latest"
    release_json=$(curl -fsS "$gh_api") || release_json=""
    download_link=$(printf '%s' "$release_json" | jq -r '.assets[]?.browser_download_url | select(test("linux.*(64|x86_64).*\.(tar\.xz|tar\.gz)"))' | head -n1 || true)
  fi

  if [[ -z "$download_link" ]]; then
    echo "Failed to determine a download link for Arduino. You can install manually from https://www.arduino.cc/en/software" >&2
    exit 3
  fi

  echo "Download link: $download_link"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' RETURN
  archive="$tmp/$(basename "$download_link")"
  echo "Downloading..."
  curl -fSL "$download_link" -o "$archive"

  echo "Extracting into $INSTALL_DIR"
  rm -rf "$INSTALL_DIR"
  mkdir -p "$INSTALL_DIR"
  tar -xJf "$archive" -C "$INSTALL_DIR" --strip-components=1

  echo "Setting executable permissions for the arduino binary"
  if [[ -f "$INSTALL_DIR/arduino" ]]; then
    chmod +x "$INSTALL_DIR/arduino"
  fi

  echo "Installed Arduino into $INSTALL_DIR"
fi

# Add udev rules for common Arduino boards
UDEV_RULES='/etc/udev/rules.d/99-arduino.rules'
cat <<UDEV | sudo tee "$UDEV_RULES" >/dev/null
# Arduino udev rules (created by install_arduino_kali.sh)
SUBSYSTEM=="tty", ATTRS{idVendor}=="2341", MODE:="0666", GROUP:="dialout"
SUBSYSTEM=="tty", ATTRS{idVendor}=="2a03", MODE:="0666", GROUP:="dialout"
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", MODE:="0666", GROUP:="dialout"
SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", MODE:="0666", GROUP:="dialout"
UDEV

echo "Reloading udev rules"
sudo udevadm control --reload-rules || true
sudo udevadm trigger || true

# Create desktop entry
mkdir -p "$DESKTOP_FILE_DIR"
desktop_file="$DESKTOP_FILE_DIR/arduino.desktop"
exec_path=""
if command -v arduino >/dev/null 2>&1; then
  exec_path=$(command -v arduino)
elif [[ -x "$INSTALL_DIR/arduino" ]]; then
  exec_path="$INSTALL_DIR/arduino"
elif [[ -x "$INSTALL_DIR/Arduino" ]]; then
  exec_path="$INSTALL_DIR/Arduino"
fi

cat > "$desktop_file" <<DESK
[Desktop Entry]
Type=Application
Name=Arduino IDE
Exec="$exec_path" %f
Icon=arduino
Terminal=false
Categories=Development;Electronics;
DESK

chmod +x "$desktop_file" || true

echo "Arduino installation complete. Desktop entry: $desktop_file"
echo "If you added udev rules, you may need to log out/in or add your user to the 'dialout' group: sudo usermod -aG dialout <youruser>"
