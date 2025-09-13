# Discord Proxy Setup Script
# This script modifies the Discord shortcut to add proxy settings and copies version.dll to the latest Discord version

# Function to read .env file
function Read-EnvFile {
    param([string]$EnvFilePath = "config.env")
    
    $envVars = @{}
    
    if (Test-Path $EnvFilePath) {
        $lines = Get-Content $EnvFilePath
        foreach ($line in $lines) {
            # Skip comments and empty lines
            if ($line -match '^\s*#' -or $line -match '^\s*$') {
                continue
            }
            
            # Parse KEY=VALUE format
            if ($line -match '^([^=]+)=(.*)$') {
                $key = $matches[1].Trim()
                $value = $matches[2].Trim()
                $envVars[$key] = $value
            }
        }
    } else {
        throw "Environment file not found: $EnvFilePath. Please create config.env with required parameters."
    }
    
    return $envVars
}

# Read configuration from .env file
$config = Read-EnvFile

# Set parameters from config
$ProxyServer = $config.PROXY_SERVER
$DiscordPath = $config.DISCORD_PATH
$VersionDllSource = $config.VERSION_DLL_SOURCE

# Validate required parameters
if (-not $ProxyServer) {
    throw "PROXY_SERVER is required in config.env"
}
if (-not $DiscordPath) {
    throw "DISCORD_PATH is required in config.env"
}
if (-not $VersionDllSource) {
    throw "VERSION_DLL_SOURCE is required in config.env"
}

Write-Host "Discord Proxy Setup" -ForegroundColor Green

# Function to find the latest Discord version directory
function Get-LatestDiscordVersion {
    param([string]$DiscordPath)
    
    $appDirs = Get-ChildItem -Path $DiscordPath -Directory -Name "app-*" | Where-Object { $_ -match "^app-\d+\.\d+\.\d+$" }
    
    if ($appDirs.Count -eq 0) {
        throw "No Discord version directories found in $DiscordPath"
    }
    
    # Sort by version number (extract version from directory name)
    $sortedDirs = $appDirs | ForEach-Object {
        $version = [regex]::Match($_, "app-(\d+)\.(\d+)\.(\d+)")
        if ($version.Success) {
            [PSCustomObject]@{
                Name = $_
                Major = [int]$version.Groups[1].Value
                Minor = [int]$version.Groups[2].Value
                Build = [int]$version.Groups[3].Value
            }
        }
    } | Sort-Object Major, Minor, Build -Descending
    
    if ($sortedDirs.Count -eq 0) {
        throw "No valid Discord version directories found"
    }
    
    $latest = $sortedDirs[0]
    return $latest.Name
}

# Function to modify Discord shortcut
function Set-DiscordShortcut {
    param([string]$ProxyServer)
    
    # Common locations for Discord shortcuts
    $shortcutPaths = @(
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Discord Inc\Discord.lnk",
        "$env:USERPROFILE\Desktop\Discord.lnk",
        "$env:PUBLIC\Desktop\Discord.lnk",
        "$env:ALLUSERSPROFILE\Microsoft\Windows\Start Menu\Programs\Discord Inc\Discord.lnk"
    )
    
    $shortcutFound = $false
    
    foreach ($shortcutPath in $shortcutPaths) {
        if (Test-Path $shortcutPath) {
            try {
                $shell = New-Object -ComObject WScript.Shell
                $shortcut = $shell.CreateShortcut($shortcutPath)
                
                # Check if proxy argument already exists
                if ($shortcut.Arguments -and $shortcut.Arguments.Contains("--proxy-server=")) {
                    $shortcutFound = $true
                    continue
                }
                
                # Add proxy argument
                if ($shortcut.Arguments) {
                    $shortcut.Arguments = "$($shortcut.Arguments) --a=--proxy-server=$ProxyServer"
                } else {
                    $shortcut.Arguments = "--a=--proxy-server=$ProxyServer"
                }
                
                $shortcut.Save()
                $shortcutFound = $true
            }
            catch {
                Write-Warning "Failed to modify shortcut: $($_.Exception.Message)"
            }
        }
    }
    
    if (-not $shortcutFound) {
        Write-Warning "No Discord shortcuts found"
    }
}

# Function to copy version.dll to latest Discord version
function Copy-VersionDll {
    param(
        [string]$SourcePath,
        [string]$DiscordPath,
        [string]$LatestVersion
    )
    
    $sourceFile = $SourcePath
    $targetDir = Join-Path $DiscordPath $LatestVersion
    $targetFile = Join-Path $targetDir "version.dll"
    
    if (-not (Test-Path $sourceFile)) {
        throw "Source file not found: $sourceFile"
    }
    
    if (-not (Test-Path $targetDir)) {
        throw "Target directory not found: $targetDir"
    }
    
    Copy-Item -Path $sourceFile -Destination $targetFile -Force
}

# Main execution
try {
    # Check if Discord directory exists
    if (-not (Test-Path $DiscordPath)) {
        throw "Discord directory not found: $DiscordPath"
    }
    
    # Check if version.dll source exists
    if (-not (Test-Path $VersionDllSource)) {
        throw "version.dll source file not found: $VersionDllSource"
    }
    
    # Find latest Discord version
    $latestVersion = Get-LatestDiscordVersion -DiscordPath $DiscordPath
    
    # Modify Discord shortcut
    Set-DiscordShortcut -ProxyServer $ProxyServer
    
    # Copy version.dll
    Copy-VersionDll -SourcePath $VersionDllSource -DiscordPath $DiscordPath -LatestVersion $latestVersion
    
    Write-Host "Setup completed successfully!" -ForegroundColor Green
    
}
catch {
    Write-Error "Setup failed: $($_.Exception.Message)"
    exit 1
}
