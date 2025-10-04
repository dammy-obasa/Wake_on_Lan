# 🖥️ Wake-on-LAN Configuration Script for Windows 11

This PowerShell script automates the configuration of **Wake-on-LAN (WoL)** settings for active Ethernet adapters on Windows 11. It enables key adapter properties, ensures the device can wake the system from sleep, and enforces the restriction that **only magic packets** can trigger wake events — all in one streamlined execution.

---

## ⚙️ Features

- Detects active Ethernet adapters
- Enables **Wake on Magic Packet**
- (Optional) Enables **Wake on Pattern Match**
- Configures device wake capability using `powercfg`
- Enforces **magic packet-only wake** behavior via WMI
- Provides clear console output for each configuration step

---

## 📋 Requirements

- Windows 11
- Administrator privileges (run PowerShell as Admin)
- Ethernet adapter with Wake-on-LAN support

---

## 🚀 Usage

1. Open PowerShell as Administrator
2. Download the Enable-WakeOnLAN.ps1
3. cd to the path where Enable-WakeOnLAN.ps1 is downloaded
4. Run the script:
   ```powershell
   .\Enable-WakeOnLAN.ps1
