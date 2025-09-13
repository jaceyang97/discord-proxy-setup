# Discord Proxy Setup

Automatically configures Discord to use a proxy server and copies `version.dll` to the latest Discord installation.

> **Disclaimer**: The `version.dll` file is sourced from [aiqinxuancai/discord-proxy](https://github.com/aiqinxuancai/discord-proxy). This project only provides an automated setup script for the original work.

## Usage

1. Double-click `setup_discord_proxy.bat`
2. Or run: `.\discord_proxy_setup.ps1`

## Auto-Startup

To run automatically on Windows startup:
1. Double-click `add_to_registry.bat`
2. The script will run every time you log in

## Configuration

Edit `config.env` to customize settings:

```env
PROXY_SERVER=http://your-proxy-server:port
DISCORD_PATH=C:\Users\YourUsername\AppData\Local\Discord
VERSION_DLL_SOURCE=path\to\your\version.dll
```

## What it does

- Finds latest Discord version (e.g., `app-1.0.9208`)
- Adds proxy argument to Discord shortcut: `--a=--proxy-server=http://127.0.0.1:1234`
- Copies `version.dll` to Discord directory
