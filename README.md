# Arduino IDE Installer for Kali Linux 🎯

<div align="center">

![Kali Linux](https://img.shields.io/badge/Kali-268BEE?style=for-the-badge&logo=kalilinux&logoColor=white)
![Arduino](https://img.shields.io/badge/Arduino-00979D?style=for-the-badge&logo=Arduino&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=GNU%20Bash&logoColor=white)

<img src="https://www.kali.org/images/kali-dragon-icon.svg" height="150px">

</div>

## 🚀 Overview

This script provides a robust installer for Arduino IDE on Kali Linux. It's designed to make the installation process as smooth as possible with multiple fallback options.

## ✨ Features

-  Multi-source installation approach:
- Primary: APT package manager
- Fallback: Official Arduino Linux bundle
-  Automatic USB device configuration
- Desktop integration
- Configurable installation directory

## Quick Start

```bash
# Make the script executable
chmod +x install_arduino.sh

# Run the installer
./install_arduino.sh
```

## Advanced Usage

```bash
# Install to custom directory
./install_arduino.sh --install-dir /path/to/custom/directory

# Show help
./install_arduino.sh --help
```

## 🔧 What the Script Does

1. 🔍 Attempts APT installation first
2. ⬇️ Falls back to downloading latest Arduino release if needed
3. 📝 Creates USB device rules for Arduino boards
4. 🖥️ Sets up desktop integration
5. 🔑 Configures user permissions


> 💡 **Note**: Log out and back in for some changes to take effect.

## 💻 Supported Devices

Pre-configured USB rules for:
- Arduino devices (VID 2341)
- Arduino.cc devices (VID 2a03)
- CH340 serial chips (VID 1a86)
- Silicon Labs CP210x (VID 10c4)

## 🐉 Why Kali Linux?

Kali Linux is not just for security testing! This installer makes it easy to use Arduino IDE on Kali Linux for:
- 🔐 Hardware security projects
- 🤖 IoT device development
- 🛠️ Penetration testing tools
- 📡 RF and wireless projects

## 🤝 Contributing

Feel free to open issues or submit pull requests if you find any improvements!

<div align="center">

---

Made with 💜 for the Kali Linux Community

</div>