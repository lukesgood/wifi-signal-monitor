# WiFi Signal Monitor for Windows

A real-time WiFi signal strength monitoring tool for Windows with a beautiful graphical interface.

> 🪟 **Windows Only** - Designed specifically for Windows 10/11 using PowerShell and native Windows WiFi APIs.

![WiFi Signal Monitor](screenshot.png)

## Features

- 📊 **Real-time Signal Graph** - Visual representation of signal strength over time
- 📡 **Signal Strength Display** - Large, color-coded percentage display
- 📈 **Network Statistics** - RSSI, speed, channel information
- 🔍 **Multiple AP Detection** - Shows all available access points for the same SSID
- 🎨 **Modern UI** - Clean, intuitive interface with smooth animations

## Requirements

- Windows 10/11
- PowerShell 5.1 or later
- WiFi adapter

## Installation

1. Download `wifi-monitor.ps1`
2. Right-click and select "Run with PowerShell"

Or use the batch file:
1. Download both `wifi-monitor.ps1` and `WiFi-Monitor.bat`
2. Double-click `WiFi-Monitor.bat`

## Usage

Simply run the application and it will automatically:
- Detect your WiFi interface
- Display current signal strength
- Show real-time graph of signal changes
- List all available access points for your network

### Understanding the Display

- **Green (70-100%)**: Excellent signal
- **Orange (50-69%)**: Good signal
- **Red (0-49%)**: Weak signal

### Available Signals Panel

Shows information about all access points broadcasting your SSID:
- Number of APs detected
- Maximum, minimum, and average signal strength
- Green text indicates stronger signals are available

## Use Cases

- 🏠 **Find Router Location** - Walk around while monitoring signal strength
- 📍 **Optimize Placement** - Find the best location for your device
- 🔧 **Troubleshoot Issues** - Identify signal drops and interference
- 🌐 **Mesh Network Monitoring** - See which AP you're connected to

## Building from Source

The application is a single PowerShell script with no external dependencies.

To create a standalone executable:
```powershell
Install-Module -Name ps2exe
Invoke-ps2exe -inputFile wifi-monitor.ps1 -outputFile WiFi-Monitor.exe -noConsole
```

## Technical Details

- Uses `netsh wlan` commands for WiFi information
- Updates every 2 seconds
- Stores last 60 data points (2 minutes of history)
- GDI+ for graph rendering

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Author

Created with ❤️ for better WiFi monitoring

## Changelog

### v1.0.0 (2025-12-04)
- Initial release
- Real-time signal monitoring
- Graphical signal history
- Multiple AP detection
- Modern UI design
